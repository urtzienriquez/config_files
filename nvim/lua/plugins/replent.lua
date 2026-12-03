local dir = vim.fn.expand("~/Documents/GitHub/replent.nvim") --[[@as string]]
if vim.fn.isdirectory(dir) == 0 then
  return
end
vim.opt.rtp:prepend(dir)

require("replent").setup({
  strategy = "neovim",
  -- <leader>r: the REPL, the same keys as R.nvim's in every language
  keymaps = {
    start_python = "<leader>ro", start_julia = "<leader>ro", start_matlab = "<leader>ro",
    close_python = "<leader>rq", close_julia = "<leader>rq", close_matlab = "<leader>rq",
    send_buffer = "<leader>rb", sync_cwd = "<leader>rd", julia_instantiate = "<leader>ri",
  },
  repl_commands = { python = "PYTHON_HISTORY=/dev/null python3 -q" },
})
