#####################################################################
## THEME

# background color for categories
c.colors.completion.category.bg = "#2c2e33"
c.colors.completion.category.border.top = "#2c2e33"
c.colors.completion.category.border.bottom = "#2c2e33"
# Background color of the completion widget
c.colors.completion.odd.bg = "#14161b"
c.colors.completion.even.bg = "#14161b"
# match color
c.colors.completion.match.fg = "#fce094"
c.colors.completion.item.selected.match.fg = "#14161b"
# Background color of the selected completion item.
c.colors.completion.item.selected.bg = "#fce094"
c.colors.completion.item.selected.border.top = "#fce094"
c.colors.completion.item.selected.border.bottom = "#fce094"
# color for prompts
c.colors.prompts.bg = "#14161b"
# completion text
c.colors.completion.fg = "#d2d4db"
# statusbar (nvimfox background and text)
c.colors.statusbar.normal.bg = "#14161b"
c.colors.statusbar.normal.fg = "#d2d4db"
c.colors.statusbar.command.bg = "#14161b"
c.colors.statusbar.command.fg = "#d2d4db"
# tabs, like Neovim's tabline: grey unselected tabs, selected on the background
c.colors.tabs.bar.bg = "#14161b"
c.colors.tabs.odd.bg = "#2c2e33"
c.colors.tabs.even.bg = "#2c2e33"
c.colors.tabs.odd.fg = "#c4c6cd"
c.colors.tabs.even.fg = "#c4c6cd"
c.colors.tabs.selected.odd.bg = "#14161b"
c.colors.tabs.selected.even.bg = "#14161b"
c.colors.tabs.selected.odd.fg = "#d2d4db"
c.colors.tabs.selected.even.fg = "#d2d4db"
# downloads bar
c.colors.downloads.bar.bg = "#14161b"

# use dark mode by default if the webpage "offers" it
config.set("colors.webpage.preferred_color_scheme", "dark")

# disable scrollbar
config.set("scrolling.bar", "never")
config.set("completion.scrollbar.width", 0)
c.qt.args = [
    "enable-features=OverlayScrollbar,OverlayScrollbarFlashAfterAnyScrollUpdate,OverlayScrollbarFlashWhenMouseEnter"
]

# vertical tabs
config.set("tabs.position", "top")

# # hidden tabs and statusbar by default
# config.set("statusbar.show", "in-mode")
# config.set("tabs.show", "switching")
