#####################################################################
## THEME

# background color for categories
c.colors.completion.category.bg = "#2c2e33"
c.colors.completion.category.border.top = "#2c2e33"
c.colors.completion.category.border.bottom = "#2c2e33"
# Background color of the completion widget
c.colors.completion.odd.bg = "#17191e"
c.colors.completion.even.bg = "#17191e"
# match color
c.colors.completion.match.fg = "#cdb779"
c.colors.completion.item.selected.match.fg = "#17191e"
# Background color of the selected completion item.
c.colors.completion.item.selected.bg = "#cdb779"
c.colors.completion.item.selected.border.top = "#cdb779"
c.colors.completion.item.selected.border.bottom = "#cdb779"
# color for prompts
c.colors.prompts.bg = "#17191e"
# completion text
c.colors.completion.fg = "#c4c6cd"
# statusbar (nvimfox background and text)
c.colors.statusbar.normal.bg = "#17191e"
c.colors.statusbar.normal.fg = "#c4c6cd"
c.colors.statusbar.command.bg = "#17191e"
c.colors.statusbar.command.fg = "#c4c6cd"
# tabs, like Neovim's tabline: grey unselected tabs, selected on the background
c.colors.tabs.bar.bg = "#17191e"
c.colors.tabs.odd.bg = "#2c2e33"
c.colors.tabs.even.bg = "#2c2e33"
c.colors.tabs.odd.fg = "#c4c6cd"
c.colors.tabs.even.fg = "#c4c6cd"
c.colors.tabs.selected.odd.bg = "#17191e"
c.colors.tabs.selected.even.bg = "#17191e"
c.colors.tabs.selected.odd.fg = "#c4c6cd"
c.colors.tabs.selected.even.fg = "#c4c6cd"
# downloads bar
c.colors.downloads.bar.bg = "#17191e"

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
