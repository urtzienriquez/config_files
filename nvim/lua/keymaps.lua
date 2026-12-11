-- detach neovim
vim.keymap.set("n", "ZD", ":detach<CR>", { silent = true, desc = "detach" })

-- highlight word
vim.keymap.set("n", "<leader>h", function()
  vim.fn.setreg("/", [[\<]] .. vim.fn.expand("<cword>") .. [[\>]])
  vim.o.hlsearch = true
end, {desc = "highlight"})

-- Resize windows
vim.keymap.set("n", "<M-Left>", ":vertical resize +5<CR>", { silent = true, desc = "Resize vertically +" })
vim.keymap.set("n", "<M-Right>", ":vertical resize -5<CR>", { silent = true, desc = "Resize vertically -" })
vim.keymap.set("n", "<M-Up>", ":resize +5<CR>", { silent = true, desc = "Resize horizontally +" })
vim.keymap.set("n", "<M-Down>", ":resize -5<CR>", { silent = true, desc = "Resize horizontally -" })

-- Swallow Alt+digit (ghostty tab-switch leaks raw ESC+digit through when goto_tab doesn't change tabs)
for i = 1, 9 do
  vim.keymap.set({ "n", "i", "v", "t" }, "<M-" .. i .. ">", "<Nop>")
end

-- Split navigation (seamless with ghostty panes, see ghostty/config "navigate panes")
local ghostty_nav = vim.env.TERM_PROGRAM == "ghostty" and vim.env.WAYLAND_DISPLAY ~= nil
  and vim.fn.executable("wtype") == 1

-- press ctrl+alt+shift+<key> through the compositor so ghostty sees it
local function ghostty_chord(key)
  vim.system({ "wtype", "-M", "ctrl", "-M", "alt", "-M", "shift", "-k", key,
    "-m", "shift", "-m", "alt", "-m", "ctrl" })
end

-- inside a Rex pane (rextty): at an nvim edge, ask rextty to move to the next pane
local rex_nav = vim.env.TERM_PROGRAM == "rex" and vim.fn.executable("rex") == 1
local rex_dirs = { h = "left", j = "down", k = "up", l = "right" }

local function nav(dir)
  local win = vim.fn.winnr()
  vim.cmd("wincmd " .. dir)
  if vim.fn.winnr() ~= win then return end
  if rex_nav then
    vim.system({ "rex", "--autostart=false", "-C", "rextty", "do", "pane.focus", "direction=" .. rex_dirs[dir] })
  elseif ghostty_nav then
    ghostty_chord(dir) -- at an nvim edge: hand off to ghostty
  end
end

for dir, name in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  vim.keymap.set("n", "<M-" .. dir .. ">", function() nav(dir) end, { desc = "Move to split " .. name })
  vim.keymap.set("t", "<M-" .. dir .. ">", function()
    vim.cmd("stopinsert")
    nav(dir)
  end, { desc = "Move to split " .. name .. " (terminal)" })
end

if ghostty_nav then
  local group = vim.api.nvim_create_augroup("GhosttyNav", { clear = true })
  vim.api.nvim_create_autocmd({ "VimEnter", "VimResume" }, {
    group = group,
    callback = function()
      if #vim.api.nvim_list_uis() > 0 then ghostty_chord("F11") end -- activate_key_table:nvim
    end,
  })
  vim.api.nvim_create_autocmd({ "VimLeavePre", "VimSuspend" }, {
    group = group,
    callback = function()
      if #vim.api.nvim_list_uis() == 0 then return end
      vim.system({ "wtype", "-M", "ctrl", "-M", "alt", "-M", "shift", "-k", "F12",
        "-m", "shift", "-m", "alt", "-m", "ctrl" }):wait() -- deactivate before exit
    end,
  })
end

-- Half page up/down, keeping cursor centered
vim.keymap.set("n", "<C-d>", "<C-d>zz", { noremap = true, desc = "Jump half page down" })
vim.keymap.set("n", "<C-u>", "<C-u>zz", { noremap = true, desc = "Jump half page up" })

-- Better paste: don't overwrite register in visual mode
vim.keymap.set("x", "p", [["_dP]], { desc = "Paste without overwriting register" })

-- Search: center results
vim.keymap.set("n", "n", "nzzzv", { desc = "Next search result (centered)" })
vim.keymap.set("n", "N", "Nzzzv", { desc = "Previous search result (centered)" })

-- open Guh
vim.keymap.set("n", "<leader>gu", function()
  vim.cmd("Guh")
end, { noremap = true, desc = "Open Guh" })

-- Execute Lua
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("lua-keymaps", { clear = true }),
  pattern = "lua",
  callback = function()
    vim.keymap.set(
      "n",
      "<localleader><localleader>e",
      "<CMD>silent update<BAR>source %<CR>",
      { desc = "exec lua file" }
    )
    vim.keymap.set("n", "<localleader>e", ":.lua<CR>", { desc = "exec lua line" })
    vim.keymap.set("v", "<localleader>e", ":lua<CR>", { desc = "exec lua block" })
  end,
  desc = "Execute Lua keymaps in Lua buffers",
})

-- Add all case variants of a word to spellfile
vim.api.nvim_create_user_command("ZgVariants", function()
  local word = vim.fn.expand("<cword>")
  ---@cast word string
  local variants = {
    word:lower(),
    word:sub(1, 1):upper() .. word:sub(2):lower(),
    word:upper(),
  }
  for _, v in ipairs(variants) do
    vim.cmd("silent spellgood " .. v)
  end
  vim.notify("Added variants of '" .. word .. "' to spellfile", vim.log.levels.INFO)
end, {})
vim.keymap.set(
  "n",
  "zg",
  ":ZgVariants<CR>",
  { noremap = true, silent = true, desc = "add variants of words to spellfile" }
)

-- cd to current buffers directory
vim.keymap.set("n", "cd", function()
  local dir = vim.fn.expand("%:p:h")
  ---@cast dir string
  vim.api.nvim_set_current_dir(dir)
  print(dir)
end, { desc = "CWD to buffer" })

-- go to help page of the text under the cursor with help!
vim.keymap.set("n", "vK", ":help!<CR>", { noremap = true, silent = true })

-- lsp
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("lsp-attach-keymaps", { clear = true }),
  callback = function(event)
    local opts = { buffer = event.buf, silent = true }
    vim.keymap.set("n", "<leader>k", function()
      vim.diagnostic.open_float({ border = "single" })
    end, vim.tbl_extend("force", opts, { desc = "Show diagnostic" }))
  end,
})

-- (LaTeX, Rnoweb, jnoweb and R Markdown: built with manuscript.nvim, see plugins/manuscript.lua)

-- love2d run
vim.api.nvim_create_autocmd("BufEnter", {
  group = vim.api.nvim_create_augroup("love2d-maps", { clear = true }),
  pattern = "*.lua",
  callback = function()
    local root = vim.fs.root(0, { "main.lua" })
    if not root then
      return
    end
    vim.keymap.set("n", "<leader>cr", function()
      vim.cmd("write")
      vim.fn.jobstart({ "love", root }, { detach = true })
    end, { buffer = true, desc = "Run Love2D game" })
  end,
})

-- toggles
vim.api.nvim_create_autocmd("UIEnter", {
  once = true,
  callback = function()
    local function toggle(option, on_val, off_val)
      return function()
        if vim.o[option] == off_val then
          vim.o[option] = on_val
          vim.notify(option .. " enabled", vim.log.levels.INFO)
        else
          vim.o[option] = off_val
          vim.notify(option .. " disabled", vim.log.levels.INFO)
        end
      end
    end
    vim.keymap.set("n", "<leader>uS", toggle("spell", true, false), { desc = "Toggle Spelling" })
    vim.keymap.set("n", "<leader>us", function()
      if vim.bo.spelllang == "es_es" then
        vim.cmd("SpellEN")
      else
        vim.cmd("SpellES")
      end
    end, { desc = "Toggle Spell Language" })
    vim.keymap.set("n", "<leader>uw", toggle("wrap", true, false), { desc = "Toggle Wrap" })
    vim.keymap.set("n", "<leader>uo", toggle("scrolloff", 10, 0), { desc = "Toggle Scrolloff" })
    vim.keymap.set("n", "<leader>uc", toggle("cursorlineopt", "both", "number"), { desc = "Toggle Cursorline" })
    vim.keymap.set("n", "<leader>ul", toggle("relativenumber", true, false), { desc = "Toggle Relative Numbers" })
    vim.keymap.set("n", "<leader>uL", function()
      vim.wo.number = not vim.wo.number
      vim.o.relativenumber = vim.wo.number
      vim.notify("line numbers " .. (vim.wo.number and "enabled" or "disabled"), vim.log.levels.INFO)
    end, { desc = "Toggle All Line Numbers" })
    vim.keymap.set("n", "<leader>ub", function()
      -- nightfox.nvim follows 'background' within the active family
      -- (nvimfox <-> nvimfox-light, nightfox <-> dayfox).
      vim.o.background = vim.o.background == "dark" and "light" or "dark"
      vim.notify("colorscheme = " .. tostring(vim.g.colors_name), vim.log.levels.INFO)
    end, { desc = "Toggle Background" })
    vim.keymap.set("n", "<leader>ux", function()
      vim.o.conceallevel = vim.o.conceallevel > 0 and 0 or 2
      vim.notify("Conceal " .. (vim.o.conceallevel > 0 and "enabled" or "disabled"), vim.log.levels.INFO)
    end, { desc = "Toggle Conceal" })
    vim.keymap.set("n", "<leader>ud", function()
      vim.diagnostic.enable(not vim.diagnostic.is_enabled())
      vim.notify("Diagnostics " .. (vim.diagnostic.is_enabled() and "enabled" or "disabled"), vim.log.levels.INFO)
    end, { desc = "Toggle Diagnostics" })
    vim.keymap.set("n", "<leader>uh", function()
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
      vim.notify("Inlay hints " .. (vim.lsp.inlay_hint.is_enabled() and "enabled" or "disabled"), vim.log.levels.INFO)
    end, { desc = "Toggle Inlay Hints" })
    vim.keymap.set("n", "<leader>uT", function()
      local buf = vim.api.nvim_get_current_buf()
      ---@diagnostic disable-next-line: unnecessary-if
      if vim.treesitter.highlighter.active[buf] then
        vim.treesitter.stop(buf)
        vim.notify("Treesitter disabled", vim.log.levels.INFO)
      else
        vim.treesitter.start(buf)
        vim.notify("Treesitter enabled", vim.log.levels.INFO)
      end
    end, { desc = "Toggle Treesitter" })
  end,
})
