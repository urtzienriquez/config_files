-- Make user-installed tools visible, e.g. on remotes via `:connect ssh://` (no shell rc there)
local local_bin = vim.fs.normalize("~/.local/bin")
if not (":" .. vim.env.PATH .. ":"):find(":" .. local_bin .. ":", 1, true) then
  vim.env.PATH = local_bin .. ":" .. vim.env.PATH
end

require("options")
require("autocmds")
require("pack")
require("lsp")
require("keymaps")
