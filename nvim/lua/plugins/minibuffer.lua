-- experimental: one bottom "minibuffer" for vim.ui.select/input and fzf-lua
-- (needs ui2, enabled in options.lua; its fzf-lua integration is in plugins/fzf-lua.lua)

vim.g.minibuffer = {
  -- don't resize windows for the minibuffer: their text stays in place (instead of being pushed up),
  -- and the minibuffer covers their bottom lines
  dynamic_window_resize = false,
  -- leave the cmdline alone: no completion panel, no completion while typing, 'wildmode' untouched
  cmd = { enabled = false, autotrigger = false },
}

vim.pack.add({ "https://github.com/simifalaye/minibuffer.nvim" })

local minibuffer = require("minibuffer")

vim.ui.select = require("minibuffer.builtin.ui_select")
vim.ui.input = require("minibuffer.builtin.ui_input")

vim.keymap.set("n", "<leader><CR>", function()
  minibuffer.resume(true)
end, { desc = "Resume minibuffer" })
