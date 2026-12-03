local dir = vim.fn.expand("~/Documents/GitHub/citeref.nvim") --[[@as string]]
if vim.fn.isdirectory(dir) == 0 then
  return
end
vim.opt.rtp:prepend(dir)

require("citeref").setup({
  backend = "fzf",
  bib_files = { "~/Documents/zotero.bib" },
  default_latex_format = "parencite",
  picker = { rnoweb_labels = "tex_only" },
  -- <leader>aX in normal mode as <C-a>X in insert mode: a citation (aa), and the rest as citeref's
  -- (inline code, ac / <C-a>c, is R.nvim's and jnoweb's: plugins/r-nvim.lua, after/ftplugin/jnoweb.lua)
  keymaps = { cite_n = "<leader>aa" },
})
