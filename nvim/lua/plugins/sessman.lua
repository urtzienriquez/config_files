local dir = vim.fn.expand("~/Documents/GitHub/sessman.nvim") --[[@as string]]
if vim.fn.isdirectory(dir) == 0 then
  return
end
vim.opt.rtp:prepend(dir)

-- Saved sessions are kept up to date (terminals and replent's REPLs included)
vim.g.sessman_autosave = true

vim.keymap.set("n", "<leader>ss", "<Cmd>Session<CR>", { desc = "session manager" })
-- one list for every session, open or saved (the open ones first)
vim.keymap.set("n", "<leader>sp", "<Cmd>Session project<CR>", { desc = "Open a session" })
vim.keymap.set("n", "<leader>so", "<Cmd>Session open<CR>", { desc = "Open a session" })
vim.keymap.set("n", "<leader>s-", "<Cmd>Session -<CR>", { desc = "Previous session" })
vim.keymap.set("n", "<leader>sw", "<Cmd>Session save<CR>", { desc = "save session" })
