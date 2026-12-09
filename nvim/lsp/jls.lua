-- jls: Julia language server (~/Documents/GitHub/jls), written in C like rls. Completion, hover,
-- signatures, definitions, references, rename, symbols; syntax errors and its own linting (unused
-- variables, undefined names, wrong arguments to your functions); JuliaFormatter formatting;
-- test set code lenses, call/type hierarchies, implementations, semantic tokens, folding, links.
-- Packages are indexed once per version into ~/.cache/jls by a short-lived Julia (never
-- precompiling anything: a package that isn't precompiled is read from its source instead).

return {
  cmd = { "jls" },
  -- what jls's code lenses run (client side)
  commands = {
    -- "▶ Run testset": the @testset's code in the Julia REPL (replent's), with Test loaded
    ["jls.runTestset"] = function(cmd)
      require("replent").send("using Test\n" .. cmd.arguments[1], "julia")
    end,
  },
  filetypes = { "julia", "quarto", "jnoweb", "jmd" },
  root_dir = function(buf, on_dir)
    -- a Quarto document: only if it has Julia chunks (```{julia})
    if vim.bo[buf].filetype == "quarto"
      and vim.api.nvim_buf_call(buf, function() return vim.fn.search([=[^\s*```\+\s*{\s*julia[ ,}]]=], "nw") end) == 0
    then
      return
    end
    on_dir(vim.fs.root(buf, { "Project.toml", "JuliaProject.toml", ".git" }))
  end,
  -- one jls for every Julia buffer, whatever its project: jls keeps each project's files apart
  reuse_client = function(client, config) return client.name == config.name and not client:is_stopped() end,
  init_options = {},
  on_attach = function(client, buf)
    vim.lsp.codelens.enable(true, { bufnr = buf })
    vim.keymap.set("n", "grl", vim.lsp.codelens.run, { buffer = buf, desc = "Run code lens" })
  end,
}
