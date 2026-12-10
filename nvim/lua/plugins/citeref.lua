local dir = vim.fn.expand("~/Documents/GitHub/citeref.nvim") --[[@as string]]
if vim.fn.isdirectory(dir) == 0 then
  return
end
vim.opt.rtp:prepend(dir)

-- set up on first use, not at startup: when anything loads citeref's options (the first buffer of its
-- filetypes, its commands)
require("on_require")("citeref.config", function(config)
  config.set({
    backend = "fzf",
    bib_files = { "~/Documents/zotero.bib" },
    default_latex_format = "parencite",
    picker = { rnoweb_labels = "tex_only", layout = "horizontal" }, -- (preview at the right: fits the minibuffer)
    -- <leader>aX in normal mode as <C-a>X in insert mode: a citation (aa), and the rest as citeref's
    -- (inline code, ac / <C-a>c: plugins/replent.lua, after/ftplugin/jnoweb.lua)
    keymaps = { cite_n = "<leader>aa" },
  })
end)
