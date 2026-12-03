local dir = vim.fn.expand("~/Documents/GitHub/bs.nvim") --[[@as string]]
if vim.fn.isdirectory(dir) == 0 then
  return
end
vim.opt.rtp:prepend(dir)

require("bs").setup({})
