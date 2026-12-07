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
# tabs, like Neovim's tabline: grey unselected tabs, selected on the background.
# Unselected titles muted (no editor below the bar to connect the selected tab).
c.colors.tabs.bar.bg = "#2c2e33"
c.colors.tabs.odd.bg = "#2c2e33"
c.colors.tabs.even.bg = "#2c2e33"
c.colors.tabs.odd.fg = "#7d8086"
c.colors.tabs.even.fg = "#7d8086"
c.colors.tabs.selected.odd.bg = "#17191e"
c.colors.tabs.selected.even.bg = "#17191e"
c.colors.tabs.selected.odd.fg = "#c4c6cd"
c.colors.tabs.selected.even.fg = "#c4c6cd"
# selected tab in bold, like Neovim's TabLineSel
c.fonts.tabs.selected = "bold default_size default_family"
# pinned tabs look like the other tabs
c.colors.tabs.pinned.odd.bg = "#2c2e33"
c.colors.tabs.pinned.even.bg = "#2c2e33"
c.colors.tabs.pinned.odd.fg = "#7d8086"
c.colors.tabs.pinned.even.fg = "#7d8086"
c.colors.tabs.pinned.selected.odd.bg = "#17191e"
c.colors.tabs.pinned.selected.even.bg = "#17191e"
c.colors.tabs.pinned.selected.odd.fg = "#c4c6cd"
c.colors.tabs.pinned.selected.even.fg = "#c4c6cd"
# tab load indicator
c.colors.tabs.indicator.start = "#86b1cf"
c.colors.tabs.indicator.stop = "#90b89a"
c.colors.tabs.indicator.error = "#cf9c96"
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
