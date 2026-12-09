-- hooks
vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == "nvim-treesitter" and (kind == "install" or kind == "update") then
      if not ev.data.active then
        vim.cmd.packadd("nvim-treesitter")
      end
      vim.cmd("TSUpdate")
    end
    if name == "LuaSnip" and (kind == "install" or kind == "update") then
      vim.system({ "make", "install_jsregexp" }, { cwd = ev.data.path }):wait()
    end
  end,
})

----------------------------------------
-- builtin plugins

vim.cmd("packadd nvim.undotree")

----------------------------------------
-- plugins

for _, name in ipairs({
  "minibuffer", -- (first: it wraps nvim_open_win, vim.ui.select/input)
  "dirvish",
  "mini-clue",
  "nvim-surround",
  "gitsigns",
  "fzf-lua",
  "treesitter",
  "plenary",
  "blink-cmp",
  "mason",
  "build",
  "dap",
  "conform",
  "quicker",
  "fugitive",
  "guh",
  "nightfox",
  "zotero",
  "citeref",
  "replent",
  "sessman",
  "bs",
  "neoffice",
  "manuscript",
}) do
  local ok, err = pcall(require, "plugins." .. name)
  if not ok then
    vim.notify(err, vim.log.levels.WARN)
  end
end
