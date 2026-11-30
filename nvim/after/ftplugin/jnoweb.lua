-- (chunks: painted by nightfox, as in Rnoweb and R Markdown)

-- inline code, as \Sexpr{} in Rnoweb
vim.keymap.set("i", "<C-a>c", "\\Sexpr{}<Left>", { buffer = true, desc = "Add inline Julia code" })
vim.keymap.set("n", "<leader>ac", "i\\Sexpr{}<Left>", { buffer = true, desc = "Add inline Julia code" })

require("julia_latex").setup(0)
