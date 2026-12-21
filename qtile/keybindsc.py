import subprocess
import os
import json
from pathlib import Path

from libqtile import qtile
from libqtile.config import Key, KeyChord
from libqtile.lazy import lazy

from groupsc import groups

mod = "mod4"
alt = "mod1"
terminal = "rextty"


def swap_screens():
    @lazy.function
    def __inner(qtile):
        if len(qtile.screens) < 2:
            return

        # Get current screen index
        current_screen_index = qtile.screens.index(qtile.current_screen)

        # Calculate other screen index (works for 2+ screens)
        other_screen_index = (current_screen_index + 1) % len(qtile.screens)

        # Get the groups from both screens
        current_group = qtile.current_screen.group
        other_group = qtile.screens[other_screen_index].group

        # Swap the groups without changing focus
        qtile.screens[other_screen_index].set_group(current_group)
        qtile.current_screen.set_group(other_group)

    return __inner


def scale_floating_window(scale_factor):
    @lazy.function
    def _inner(qtile):
        window = qtile.current_window
        if window and window.floating:
            # Get current dimensions
            current_width = window.width
            current_height = window.height

            # Calculate new dimensions (scaled proportionally)
            new_width = int(current_width * scale_factor)
            new_height = int(current_height * scale_factor)

            # Calculate deltas
            delta_width = new_width - current_width
            delta_height = new_height - current_height

            # Resize
            window.resize_floating(delta_width, delta_height)

    return _inner


config_dir = os.path.expanduser("~/.config/qtile/")
local_settings_path = os.path.join(config_dir, "local_settings.json")

HEADPHONES_MAC = "00:00:00:00:00:00"

if os.path.exists(local_settings_path):
    with open(local_settings_path, "r") as f:
        data = json.load(f)
        HEADPHONES_MAC = data.get("headphones_mac", HEADPHONES_MAC)


# These functions run inside qtile. On Wayland qtile is the display server, so
# anything slow (notify-send waiting for dunst, bluetoothctl connect) must not
# block, or the whole screen freezes until it returns.
def notify(title, body):
    subprocess.Popen(["notify-send", title, body])


def toggle_headphones(qtile):
    mac = HEADPHONES_MAC
    if mac == "00:00:00:00:00:00":
        notify("Error", "Headphones MAC not configured")
        return

    check_cmd = f"bluetoothctl info {mac} | grep 'Connected: yes'"
    connected = subprocess.run(check_cmd, shell=True, capture_output=True)

    if connected.returncode == 0:
        subprocess.Popen(
            f"bluetoothctl disconnect {mac}; "
            "notify-send 'Bluetooth' 'Monitor III Disconnected'",
            shell=True,
        )
    else:
        subprocess.Popen(
            f"bluetoothctl connect {mac}; "
            "notify-send 'Bluetooth' 'Connecting to Monitor III...'",
            shell=True,
        )


def toggle_smartlock(qtile):
    result = subprocess.run(["pgrep", "-f", "smartlock.sh"], capture_output=True)

    if result.returncode == 0:
        subprocess.run(["pkill", "-f", "smartlock.sh"])
        notify("Smartlock", "Screen lock disabled")
    else:
        subprocess.Popen(
            [os.path.expanduser("~/.config/qtile/smartlock.sh")],
            start_new_session=True,
        )
        notify("Smartlock", "Screen lock enabled")


# xkb options (also used by wl_input_rules in config.py)
KB_OPTIONS = "lv3:ralt_switch,compose:menu"
_kb_layout = "us"


def set_kbd(qtile, layout):
    """Set the layout on all keyboards, and keep it when devices are added.

    Every time an input device appears (e.g. the virtual keyboard each wtype
    call creates, like nvim's ghostty-nav autocmds), qtile re-applies
    wl_input_rules to *all* keyboards, so the rule has to follow the layout.
    Used by the toggle key and the kl shell function (.zsh_aliases).
    """
    global _kb_layout
    if not layout:
        return
    _kb_layout = layout
    rule = qtile.config.wl_input_rules.get("type:keyboard")
    if rule is not None:
        rule.kb_layout = layout
    qtile.core.set_keymap(layout, KB_OPTIONS, None)


def toggle_kbd(qtile):
    set_kbd(qtile, "es" if _kb_layout == "us" else "us")


# select an area; save it to ~/Pictures/Screenshots and copy it
SCREENSHOT = (
    "sh -c 'd=$HOME/Pictures/Screenshots; mkdir -p \"$d\"; "
    "f=\"$d/$(date +%F_%H-%M-%S).png\"; "
    "grim -g \"$(slurp)\" \"$f\" && wl-copy < \"$f\" && notify-send Screenshot \"$f\"'"
)


FZF_CONFIG = Path.home() / ".config/zsh/.fzf_config"
BAT_THEME_FILE = Path.home() / ".config/zsh/.bat_theme"


def update_fzf_config(is_dark: bool):
    FZF_CONFIG.parent.mkdir(parents=True, exist_ok=True)
    base = """--height 85%
--layout=reverse
--scrollbar='█'
--bind 'ctrl-v:toggle-preview'
--bind 'ctrl-u:preview-up,ctrl-d:preview-down'
--bind 'ctrl-r:first,ctrl-e:last'
"""
    # fzf's own default colors. Its default base scheme assumes a dark
    # background, so light mode only selects fzf's built-in light scheme.
    color = "" if is_dark else "--color=light\n"
    FZF_CONFIG.write_text(f"{color}{base}")


def update_bat_theme_file(is_dark: bool):
    BAT_THEME_FILE.parent.mkdir(parents=True, exist_ok=True)
    # bat theme names (~/.config/bat/themes), matching nvimfox's palette
    BAT_THEME_FILE.write_text("nvim_dark" if is_dark else "nvim_light")


def toggle_colorscheme(qtile):
    # Get current GNOME color scheme
    current_scheme = (
        subprocess.check_output(
            ["gsettings", "get", "org.gnome.desktop.interface", "color-scheme"]
        )
        .decode("utf-8")
        .strip()
        .replace("'", "")
    )

    is_current_dark = current_scheme == "prefer-dark"
    new_scheme = "prefer-light" if is_current_dark else "prefer-dark"
    is_dark = not is_current_dark  # final state after toggle

    notification = "Dark Mode" if is_dark else "Light Mode"

    # Apply GNOME theme
    subprocess.run(
        [
            "gsettings",
            "set",
            "org.gnome.desktop.interface",
            "color-scheme",
            new_scheme,
        ]
    )

    # GTK3 apps (e.g. gcr-prompter used by pinentry-gnome3) ignore color-scheme
    # and only follow gtk-theme, so keep it in sync.
    subprocess.run(
        [
            "gsettings",
            "set",
            "org.gnome.desktop.interface",
            "gtk-theme",
            "Adwaita-dark" if is_dark else "Adwaita",
        ]
    )

    # Notify success
    notify("Theme Toggled", f"Switched to {notification}")

    # Push the change to any running Neovim instances (nightfox listens for
    # SIGWINCH) instead of relying on them to poll for it.
    subprocess.run(["pkill", "-WINCH", "-x", "nvim"])

    # fzf update
    try:
        update_fzf_config(is_dark)
    except Exception as e:
        notify("FZF Theme Error", str(e))

    # bat/man theme update (zsh reads this file instead of polling gsettings)
    try:
        update_bat_theme_file(is_dark)
    except Exception as e:
        notify("Bat Theme Error", str(e))


launcher_keys = [
    Key(
        [],
        "f",
        lazy.spawn("ghostty +new-window --title='fzf-nova' \
                    -e bash -c 'source ~/.bashrc &>/dev/null \
                    && $HOME/config_files/fzf-nova/fzf-nova'"),
        desc="Launch fzf-nova",
    ),
    Key(
        [],
        "g",
        lazy.spawn("env XDG_CURRENT_DESKTOP=GNOME gnome-control-center"),
        desc="Launch gnome control center",
    ),
    Key(
        [],
        "Return",
        lazy.spawn(terminal),
        desc="Launch terminal",
    ),
    Key(
        [],
        "d",
        lazy.spawn("raddbg"),
        desc="Launch rad debugger",
    ),
    Key(
        [],
        "q",
        lazy.spawn("gnome-terminal"),
        desc="Launch gnome terminal",
    ),
    Key(
        [],
        "c",
        lazy.spawn("ghostty +new-window --title='calendar' -e calcurse"),
        desc="Launch calendar",
    ),
    Key(
        [],
        "n",
        lazy.spawn("jupyter-lab"),
        desc="Launch jupyter lab",
    ),
    Key(
        [],
        "y",
        lazy.spawn("ghostty +new-window --title='yazi' -e yazi"),
        desc="Launch yazi file manager",
    ),
    Key(
        [],
        "l",
        lazy.spawn("libreoffice --writer"),
        desc="Launch libreoffice writer",
    ),
    Key(
        [],
        "w",
        lazy.spawn("wordcraft"),
        desc="Launch wordcraft",
    ),
    Key(
        [],
        "b",
        lazy.spawn("librewolf"),
        desc="Launch librewolf",
    ),
    Key(
        [],
        "j",
        # --desktop-file-name sets the app_id that groupsc.py matches
        lazy.spawn("qutebrowser --desktop-file-name web"),
        desc="Launch qutebrowser",
    ),
    Key(
        [],
        "t",
        lazy.spawn(
            "qutebrowser --basedir /home/urtzi/.config/quteyoutube \
                    --desktop-file-name youtube",
        ),
        desc="Launch qutebrowser for youtube",
    ),
    Key(
        [],
        "z",
        lazy.spawn("zotero"),
        desc="Launch zotero",
    ),
    Key(
        [],
        "v",
        lazy.spawn("vectorcraft"),
        desc="Launch vectorcraft",
    ),
    Key(
        [],
        "p",
        lazy.spawn("photocraft"),
        desc="Launch photocraft",
    ),
    Key(
        [],
        "o",
        lazy.spawn("zoom"),
        desc="Launch zoom",
    ),
    Key(
        [],
        "s",
        lazy.spawn(SCREENSHOT),
        desc="Launch screenshot with keyboard",
    ),
]

keys = [
    Key(
        [mod],
        "b",
        lazy.function(toggle_colorscheme),
        desc="Toggle between Dark (Nightfox) and Light (Dayfox) themes",
    ),
    Key(
        [mod],
        "s",
        lazy.function(toggle_smartlock),
        desc="Toggle smartlock suspend",
    ),
    Key(
        [mod, alt],
        "p",
        lazy.spawn(
            f'bash -c \'if bluetoothctl info {HEADPHONES_MAC} | grep -q "Connected: yes"; '
            f'then bluetoothctl disconnect {HEADPHONES_MAC} && notify-send "Bluetooth" "Disconnected"; '
            f'else bluetoothctl connect {HEADPHONES_MAC} && notify-send "Bluetooth" "Connecting..."; fi\''
        ),
        desc="Toggle Marshall Headphones",
    ),
    Key(
        [mod, "control"],
        "p",
        lazy.function(toggle_headphones),
        desc="Toggle Marshall Headphones",
    ),
    Key(
        [mod, "control"],
        "r",
        lazy.reload_config(),
        desc="Reload the config",
    ),
    Key(
        [mod],
        "i",
        lazy.function(toggle_kbd),
        desc="Toggle keyboard input",
    ),
    # session management
    Key(
        [mod, "control", "shift"],
        "x",
        lazy.spawn("ghostty +new-window --title='fzf-nova' \
                    -e bash -c 'source ~/.bashrc &>/dev/null \
                    && $HOME/config_files/fzf-nova/_session,--.manage.session'"),
        desc="Manage Qtile session",
    ),
    # monitors
    Key(
        [mod],
        "m",
        lazy.next_screen(),
        desc="Next monitor",
    ),
    Key(
        [mod, "control"],
        "m",
        swap_screens(),
        desc="Swap screens, but keep focus",
    ),
    Key(
        [mod, "control", "shift"],
        "m",
        swap_screens(),
        lazy.next_screen(),
        desc="Swap screens and change focused screen",
    ),
    # windows
    Key(
        [mod],
        "h",
        lazy.layout.left(),
        desc="Move focus to left",
    ),
    Key(
        [mod],
        "l",
        lazy.layout.right(),
        desc="Move focus to right",
    ),
    Key(
        [mod],
        "j",
        lazy.layout.down(),
        desc="Move focus down",
    ),
    Key(
        [mod],
        "k",
        lazy.layout.up(),
        desc="Move focus up",
    ),
    Key(
        [mod],
        "w",
        lazy.group.next_window(),
        desc="Move window focus to other window",
    ),
    Key(
        [mod, "shift"],
        "h",
        lazy.layout.shuffle_left(),
        desc="Move window to the left",
    ),
    Key(
        [mod, "shift"],
        "l",
        lazy.layout.shuffle_right(),
        desc="Move window to the right",
    ),
    Key(
        [mod, "shift"],
        "j",
        lazy.layout.shuffle_down(),
        desc="Move window down",
    ),
    Key(
        [mod, "shift"],
        "k",
        lazy.layout.shuffle_up(),
        desc="Move window up",
    ),
    Key(
        [mod, "control"],
        "h",
        lazy.layout.grow_left(),
        desc="Grow window to the left",
    ),
    Key(
        [mod, "control"],
        "l",
        lazy.layout.grow_right(),
        desc="Grow window to the right",
    ),
    Key(
        [mod, "control"],
        "j",
        lazy.layout.grow_down(),
        desc="Grow window down",
    ),
    Key(
        [mod, "control"],
        "k",
        lazy.layout.grow_up(),
        desc="Grow window up",
    ),
    Key(
        [mod, "control"],
        "n",
        lazy.layout.normalize(),
        desc="Reset all window sizes",
    ),
    # Move floating windows with keyboard (using mod+shift+alt)
    Key(
        [mod, "shift", alt],
        "h",
        lazy.window.move_floating(-100, 0),
        desc="Move floating window left",
    ),
    Key(
        [mod, "shift", alt],
        "l",
        lazy.window.move_floating(100, 0),
        desc="Move floating window right",
    ),
    Key(
        [mod, "shift", alt],
        "j",
        lazy.window.move_floating(0, 100),
        desc="Move floating window down",
    ),
    Key(
        [mod, "shift", alt],
        "k",
        lazy.window.move_floating(0, -100),
        desc="Move floating window up",
    ),
    # Resize floating windows proportionally
    Key(
        [mod, "shift", alt],
        "i",
        scale_floating_window(1.1),
        desc="Grow floating window (keep proportions)",
    ),
    Key(
        [mod, "shift", alt],
        "u",
        scale_floating_window(0.9),
        desc="Shrink floating window (keep proportions)",
    ),
    Key(
        [mod, "shift"],
        "Return",
        lazy.layout.toggle_split(),
        desc="Toggle between split and unsplit sides of stack",
    ),
    Key(
        [mod],
        "Tab",
        lazy.next_layout(),
        desc="Toggle between layouts",
    ),
    Key(
        [mod],
        "f",
        lazy.window.toggle_fullscreen(),
        desc="Toggle fullscreen on the focused window",
    ),
    Key(
        [mod],
        "n",
        lazy.window.toggle_floating(),
        desc="Toggle floating on the focused window",
    ),
    Key(
        [mod],
        "q",
        lazy.window.kill(),
        desc="Kill focused window",
    ),
    Key(
        [],
        "Print",
        lazy.spawn(SCREENSHOT),
        desc="Launch screenshot with Print key",
    ),
    # volume
    Key(
        [],
        "XF86AudioLowerVolume",
        lazy.spawn("amixer sset Master 5%-"),
        desc="Decrease volume",
    ),
    Key(
        [],
        "XF86AudioRaiseVolume",
        lazy.spawn("amixer sset Master 5%+"),
        desc="Increase volume",
    ),
    Key(
        [],
        "XF86AudioMute",
        lazy.spawn("amixer sset Master 1+ toggle"),
        desc="Mute",
    ),
    # Brightness
    Key(
        [],
        "XF86MonBrightnessUp",
        lazy.spawn("brightnessctl -c backlight set 5%+"),
        desc="Increase brightness",
    ),
    Key(
        [],
        "XF86MonBrightnessDown",
        lazy.spawn("brightnessctl -c backlight set 5%-"),
        desc="Decrease brightness",
    ),
    # volume
    Key(
        [mod, alt],
        "j",
        lazy.spawn("amixer sset Master 5%-"),
        desc="Decrease volume",
    ),
    Key(
        [mod, alt],
        "k",
        lazy.spawn("amixer sset Master 5%+"),
        desc="Increase volume",
    ),
    Key(
        [mod, alt],
        "m",
        lazy.spawn("amixer sset Master 1+ toggle"),
        desc="Mute",
    ),
    # brightness
    Key(
        [mod, alt],
        "i",
        lazy.spawn("brightnessctl -c backlight set 5%+"),
        desc="Increase brightness",
    ),
    Key(
        [mod, alt],
        "u",
        lazy.spawn("brightnessctl -c backlight set 5%-"),
        desc="Decrease brightness",
    ),
    # Quick launcher (auto-closes after one app)
    KeyChord(
        [mod],
        "Space",
        launcher_keys,
        name="launcher",
    ),
    # Launcher with mode (stays open for multiple launches)
    KeyChord(
        [mod, "control"],
        "Space",
        launcher_keys,
        mode=True,
        name="multi-launcher",
    ),
]

# Add key bindings to switch VTs.
for vt in range(1, 8):
    keys.append(
        Key(
            ["control", "mod1"],
            f"f{vt}",
            lazy.core.change_vt(vt),
            desc=f"Switch to VT{vt}",
        )
    )

# key bindings to switch and move between groups
for i in groups:
    keys.extend(
        [
            Key(
                [mod],
                i.name,
                lazy.group[i.name].toscreen(),
                desc="Switch to group {}: {}".format(i.name, i.label),
            ),
            Key(
                [mod, "control"],
                i.name,
                lazy.window.togroup(i.name, switch_group=False),
                desc="Move focused window to group {}: {}".format(i.name, i.label),
            ),
            Key(
                [mod, "control", "shift"],
                i.name,
                lazy.window.togroup(i.name, switch_group=True),
                desc="Move focused window and switch to group {}: {}".format(
                    i.name, i.label
                ),
            ),
        ]
    )
