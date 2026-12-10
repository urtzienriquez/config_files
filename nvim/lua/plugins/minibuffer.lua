vim.g.minibuffer = {
  dynamic_window_resize = false,
  cmd = { autotrigger = false },
}

vim.pack.add({ "https://github.com/simifalaye/minibuffer.nvim" })

vim.ui.input = require("minibuffer.builtin.ui_input")
