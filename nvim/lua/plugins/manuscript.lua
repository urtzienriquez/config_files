vim.opt.rtp:prepend(vim.fn.expand("~/Documents/GitHub/manuscript.nvim") --[[@as string]])

----------------------------------------
-- keymaps: <leader>m (manuscript), in Rnoweb, jnoweb, LaTeX and R Markdown buffers; as <leader>w's in
-- Word documents: b the PDF now, w the PDF on every save, : the command (the merge, <leader>wm, is in
-- neoffice.lua: it runs in Word documents)

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("manuscript-keymaps", { clear = true }),
  pattern = { "rnoweb", "jnoweb", "tex", "plaintex", "rmd" },
  callback = function(ev)
    local function map(lhs, cmd, desc)
      vim.keymap.set("n", lhs, cmd, { buffer = ev.buf, desc = desc })
    end
    -- (as vim-fugitive's: the command on the command line, to run with <CR> or complete first)
    local function prompt(lhs, cmd, desc)
      map(lhs, ":" .. cmd .. " ", desc)
    end
    -- the PDF
    map("<leader>mb", "<Cmd>Manuscript build<CR>", "Build this part")
    map("<leader>mB", "<Cmd>Manuscript build all<CR>", "Build the whole manuscript")
    map("<leader>mw", "<Cmd>Manuscript build watch<CR>", "PDF on every save (on/off)")
    map("<leader>mc", "<Cmd>Manuscript clean<CR>", "Clean the build")
    prompt("<leader>m:", "Manuscript", "Manuscript... (anything: a variant, build as name.pdf...)")
    -- a figure (made with <leader>mf), below the cursor (<Tab>: the figures there are)
    prompt("<leader>mi", "Manuscript figure insert", "Insert a figure...")
    -- the round trip with Word
    map("<leader>me", "<Cmd>Manuscript export<CR>", "Export to Word")
    prompt("<leader>md", "Manuscript diff", "Changes as a PDF... (<CR>: since the last export or submission)")
    map("<leader>mv", "<Cmd>Manuscript versions<CR>", "Exports and submissions")
    -- the journal
    prompt("<leader>ms", "Manuscript submit", "Submit... (a variant: anon, a journal's; anonymous, named)")
    map("<leader>mr", "<Cmd>Manuscript respond<CR>", "Respond to the reviewers")
    map("<leader>ma", "<Cmd>Manuscript archive<CR>", "Archive the code and data")
  end,
})

-- a new manuscript, from anywhere (a template, then a folder)
vim.keymap.set("n", "<leader>mn", ":Manuscript new ", { desc = "New manuscript... (template, folder)" })
-- a new figure: its R script and its LaTeX overlay, made (from the project's root)
vim.keymap.set("n", "<leader>mf", ":Manuscript figure new ", { desc = "New figure..." })

-- in a figure's R script (figures/1_base/<name>.R): <leader>mb draws its panel and builds the figure
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("manuscript-figure-keymaps", { clear = true }),
  pattern = "r",
  callback = function(ev)
    if require("manuscript.figure").of_script(vim.api.nvim_buf_get_name(ev.buf)) then
      vim.keymap.set("n", "<leader>mb", "<Cmd>Manuscript build<CR>", { buffer = ev.buf, desc = "Build this figure (R, then LaTeX)" })
    end
  end,
})

-- pdfLaTeX: ~20% faster than LuaLaTeX; the templates' preambles load fontenc T1 for it. (A paper
-- that needs LuaLaTeX, with fontspec: `return { latex = "lualatex" }` in its .manuscript.lua.)
-- (the templates: the plugin's own, rnw, rmd, tex, jnw)
require("manuscript").setup({ latex = "pdflatex" })
