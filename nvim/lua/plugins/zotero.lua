local dir = vim.fn.expand("~/Documents/GitHub/zotero.nvim") --[[@as string]]
if vim.fn.isdirectory(dir) == 0 then
  return
end
vim.opt.rtp:prepend(dir)

require("zotero").setup({
  max_items = 3000,
  keymaps = { open_library = "<leader>z" },
})
