-- rls: R language server (~/Documents/GitHub/rls). Completion, hover, signatures, definitions,
-- references, rename, symbols, syntax errors and lintr diagnostics, styler formatting;
-- test code lenses, call/type hierarchies, implementations, semantic tokens, folding, links, colours.
-- Live objects (data frame columns, ...) come from console R sessions that source
-- ~/.local/share/rls/console.R (see ~/.Rprofile); they find rls through $RLS_ID (init.lua).

-- blink.cmp shows the menu on "," (a trigger character), but the space typed next hides it: in
-- a call's arguments, show rls's items again after ", " (and on a new line after a trailing ",")
local function reshow_after_comma(buf)
  vim.api.nvim_create_autocmd("TextChangedI", {
    buffer = buf,
    group = vim.api.nvim_create_augroup("rls-reshow-" .. buf, { clear = true }),
    callback = function()
      -- (after blink's own handling of the key, which hides the menu on a space)
      vim.defer_fn(function()
        if vim.api.nvim_get_current_buf() ~= buf or vim.fn.mode() ~= "i" then return end
        local ok, blink = pcall(require, "blink.cmp")
        if not ok or blink.is_menu_visible() then return end
        local row, col = unpack(vim.api.nvim_win_get_cursor(0))
        local before = vim.api.nvim_get_current_line():sub(1, col)
        local after_comma = before:match(",%s+$") ~= nil
        if not after_comma and before:match("^%s*$") and row > 1 then
          local prev = vim.api.nvim_buf_get_lines(buf, row - 2, row - 1, false)[1] or ""
          after_comma = prev:match("[,(]%s*$") ~= nil
        end
        if after_comma then blink.show({ providers = { "lsp" } }) end
      end, 20)
    end,
  })
end

-- package functions' sources (go to definition on rnorm): rls writes them here; read-only
vim.api.nvim_create_autocmd("BufReadPost", {
  group = vim.api.nvim_create_augroup("rls-pkg-source", { clear = true }),
  pattern = vim.fn.expand("~/.cache/rls/src") .. "/*",
  callback = function(ev)
    vim.bo[ev.buf].readonly = true
    vim.bo[ev.buf].modifiable = false
  end,
})

return {
  cmd = { "rls" },
  -- what rls's code lenses run (client side)
  commands = {
    -- "▶ Run test": this test_that() in the R console (replent's)
    ["rls.runTest"] = function(cmd)
      local path = vim.uri_to_fname(cmd.arguments[1]):gsub("\\", "\\\\"):gsub('"', '\\"')
      local desc = cmd.arguments[2]:gsub("\\", "\\\\"):gsub('"', '\\"')
      require("replent").send(string.format('testthat::test_file("%s", desc = "%s")', path, desc), "r")
    end,
  },
  filetypes = { "r", "rmd", "rnoweb", "quarto" },
  -- the project: the nearest directory with one of these (rls finds the same for files opened
  -- later, in other projects; without one, a file still gets rls, on its own)
  root_dir = function(buf, on_dir)
    -- a Quarto document: only if it has R chunks (```{r})
    if vim.bo[buf].filetype == "quarto"
      and vim.api.nvim_buf_call(buf, function() return vim.fn.search([=[^\s*```\+\s*{\s*r[ ,}]]=], "nw") end) == 0
    then
      return
    end
    on_dir(vim.fs.root(buf, function(name)
      return name == ".git" or name == "DESCRIPTION" or name == "renv.lock" or name == "_quarto.yml"
        or name == ".here" or name:match("%.Rproj$") ~= nil
    end))
  end,
  -- one rls (and one background R) for every R buffer, whatever its project: rls keeps each
  -- project's files apart itself
  reuse_client = function(client, config) return client.name == config.name and not client:is_stopped() end,
  init_options = {
    -- the same as the old conform formatter
    styler = "styler::tidyverse_style(indent_by = 2L, strict = TRUE)",
    -- and the tidyverse guide's rule styler leaves out: a call that doesn't fit in 80 columns
    -- (or already spans lines) gets one argument per line
    lineWidth = 80,
    -- the worker R skips ~/.Rprofile: what it needs from there
    workerInit = 'options(lintr.linter_file = "~/.lintr")',
    lint = true,
  },
  on_attach = function(client, buf)
    reshow_after_comma(buf)
    -- "▶ Run test" lenses on test_that() (run one: grl)
    vim.lsp.codelens.enable(true, { bufnr = buf })
    vim.keymap.set("n", "grl", vim.lsp.codelens.run, { buffer = buf, desc = "Run code lens" })
  end,
}
