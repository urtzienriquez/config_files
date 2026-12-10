-- one bottom "minibuffer" for vim.ui.select/input and fzf-lua
-- (needs ui2, enabled in options.lua; its fzf-lua integration is in plugins/fzf-lua.lua)

vim.g.minibuffer = {
  dynamic_window_resize = false,
  cmd = { enabled = false, autotrigger = false },
}

vim.pack.add({ "https://github.com/simifalaye/minibuffer.nvim" })

vim.ui.select = require("minibuffer.builtin.ui_select")
vim.ui.input = require("minibuffer.builtin.ui_input")
