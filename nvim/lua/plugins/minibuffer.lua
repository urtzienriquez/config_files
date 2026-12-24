local dir = vim.fn.expand("~/Documents/GitHub/minibuffer.nvim") --[[@as string]]
if vim.fn.isdirectory(dir) == 0 then
  return
end

vim.g.minibuffer = {
  dynamic_window_resize = false,
  cmd = {
    enabled = true,
    autotrigger = false,
    dynamic_height = true,
    max_height = 15,
  },
}

vim.opt.rtp:prepend(dir)

vim.ui.input = require("minibuffer.builtin.ui_input")
