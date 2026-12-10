local dir = vim.fn.expand("~/Documents/GitHub/manuscript.nvim") --[[@as string]]
if vim.fn.isdirectory(dir) == 0 then
  return
end
vim.opt.rtp:prepend(dir)

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("manuscript-keymaps", { clear = true }),
  pattern = { "rnoweb", "jnoweb", "tex", "plaintex", "rmd" },
  callback = function(ev)
    local function map(lhs, cmd, desc)
      vim.keymap.set("n", lhs, cmd, { buffer = ev.buf, desc = desc })
    end
    local function prompt(lhs, cmd, desc)
      map(lhs, ":" .. cmd .. " ", desc)
    end
    prompt("<leader>mb", "Manuscript build", "Build... (<CR>: this part; all, a variant, name.pdf)")
    prompt("<leader>md", "Manuscript diff", "Changes as a PDF... (<CR>: since the last export or submission; <Tab>: the versions)")
    map("<leader>me", "<Cmd>Manuscript export<CR>", "Export to Word")
    prompt("<leader>ms", "Manuscript submit", "Submit... (a variant: anon, a journal's; anonymous, named)")
    map("<leader>mr", "<Cmd>Manuscript respond<CR>", "Respond to the reviewers")
    map("<leader>ma", "<Cmd>Manuscript archive<CR>", "Archive the code and data")
  end,
})

vim.keymap.set("n", "<leader>mf", ":Manuscript figure ", { desc = "Figure... (new, insert)" })
vim.keymap.set("n", "<leader>mn", ":Manuscript new ", { desc = "New manuscript... (template, folder)" })

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("manuscript-figure-keymaps", { clear = true }),
  pattern = "r",
  callback = function(ev)
    if require("manuscript.figure").of_script(vim.api.nvim_buf_get_name(ev.buf)) then
      vim.keymap.set("n", "<leader>mb", ":Manuscript build ", { buffer = ev.buf, desc = "Build this figure... (R, then LaTeX)" })
    end
  end,
})

-- set up on first use, not at startup: when anything loads manuscript (its commands)
require("on_require")("manuscript", function(manuscript)
  manuscript.setup({ latex = "pdflatex" })
end)
