-- Make user-installed tools visible, e.g. on remotes via `:connect ssh://` (no shell rc there)
local local_bin = vim.fs.normalize("~/.local/bin")
if not (":" .. vim.env.PATH .. ":"):find(":" .. local_bin .. ":", 1, true) then
  vim.env.PATH = local_bin .. ":" .. vim.env.PATH
end

-- console R sessions started from here (replent's, terminals) share their objects with
-- this nvim's rls through it (see ~/.Rprofile and lsp/rls.lua)
vim.env.RLS_ID = tostring(vim.fn.getpid())

require("options")
require("autocmds")
require("pack")
require("lsp")
require("keymaps")
