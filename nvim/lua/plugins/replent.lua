local dir = vim.fn.expand("~/Documents/GitHub/replent.nvim") --[[@as string]]
if vim.fn.isdirectory(dir) == 0 then
  return
end
vim.opt.rtp:prepend(dir)

-- (R_AUTO_START=true: R starts with the first R buffer)
local auto_start = vim.env.R_AUTO_START == "true"

-- set up on first use, not at startup: when anything loads replent's options (its commands, the first R,
-- Python... buffer)
require("on_require")("replent.config", function(config)
  config.setup({
    -- R, Python, Julia and MATLAB in a terminal split; Rmd, Quarto, Rnoweb and jnoweb by chunk
    languages = {
      python = { command = "PYTHON_HISTORY=/dev/null python3 -q" },
    },
    on_attach = function(buf, lang)
      local replent = require("replent")
      local function map(mode, lhs, rhs, desc)
        vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
      end
      -- <leader>r: the REPL, the same keys in every language
      map("n", "<leader>ro", replent.start, "Start the REPL")
      map("n", "<leader>rq", replent.close, "Close the REPL")
      map("n", "<leader>rb", replent.send_buffer, "Send the buffer to the REPL")
      map("n", "<leader>rd", replent.cd, "REPL to the file's folder")
      map("n", "<CR>", replent.send_block, "Send the code at the cursor")
      map("x", "<CR>", replent.send_selection, "Send the selection")
      map("n", "]]", replent.next_chunk, "Next chunk")
      map("n", "[[", replent.prev_chunk, "Previous chunk")
      if lang == "julia" then
        map("n", "<leader>ri", replent.julia_instantiate, "Activate and instantiate the project")
      end

      -- inline R code, in the document's syntax (jnoweb's: after/ftplugin/jnoweb.lua)
      local ft = vim.bo[buf].filetype
      if ft == "rnoweb" then
        map("i", "<C-a>c", "\\Sexpr{}<Left>", "Add inline R code")
        map("n", "<leader>ac", "i\\Sexpr{}<Left>", "Add inline R code")
      elseif ft == "rmd" or (ft == "quarto" and lang == "r") then
        map("i", "<C-a>c", "`r<Space>`<Esc>i", "Add inline R code")
        map("n", "<leader>ac", "i`r<Space>`<Esc>i", "Add inline R code")
      end

      if auto_start and lang == "r" then
        auto_start = false
        replent.start("r")
      end
    end,
  })
end)
