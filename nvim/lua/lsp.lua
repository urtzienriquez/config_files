-- Enable LSP servers (deferred: load vim.lsp + enable on first real file)
local servers = {
  "clangd",
  "gopls",
  "rls",
  "matlab_language_server",
  "pyright",
  "ts_ls",
  "jls",
  "fortls",
  "emmylua_ls",
  "yamlls",
  "jsonls",
  "texlab",
  "zls",
}

vim.api.nvim_create_autocmd("FileType", {
  once = true,
  callback = function()
    vim.lsp.enable(servers)
  end,
})

-- gK: the documentation under the cursor in a split (like R.nvim's help), from any language server
vim.keymap.set("n", "gK", function()
  vim.lsp.buf_request_all(0, "textDocument/hover", function(client)
    return vim.lsp.util.make_position_params(0, client.offset_encoding)
  end, function(results)
    for _, r in pairs(results) do
      if r.result and r.result.contents then
        -- (one help split at a time, wherever the old one is: tab pages too)
        local old = vim.fn.bufnr("lsp://help")
        if old ~= -1 then
          vim.api.nvim_buf_delete(old, { force = true })
        end
        vim.cmd(vim.fn.winwidth(0) < 80 and "topleft 20new" or "20new")
        vim.bo.buftype, vim.bo.bufhidden, vim.bo.filetype = "nofile", "wipe", "markdown"
        vim.api.nvim_buf_set_name(0, "lsp://help")
        vim.api.nvim_buf_set_lines(0, 0, -1, false, vim.lsp.util.convert_input_to_markdown_lines(r.result.contents))
        vim.bo.modifiable, vim.wo.conceallevel = false, 0
        return
      end
    end
    vim.notify("No documentation here")
  end)
end, { desc = "Documentation in a split" })
