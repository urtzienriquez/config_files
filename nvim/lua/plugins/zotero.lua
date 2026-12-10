local dir = vim.fn.expand("~/Documents/GitHub/zotero.nvim") --[[@as string]]
if vim.fn.isdirectory(dir) == 0 then
  return
end
vim.opt.rtp:prepend(dir)

-- set up on first use, not at startup: when anything loads zotero's options (<leader>z, its commands)
require("on_require")("zotero.config", function(config)
  config.set({ max_items = 3000, keymaps = { open_library = false } })
end)

-- (what setup() would map, with keymaps = { open_library = "<leader>z" })
vim.keymap.set("n", "<leader>z", function()
  require("zotero").open_library()
end, { desc = "toggle library browser" })
