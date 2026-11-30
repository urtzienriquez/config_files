vim.pack.add({ "https://github.com/nvim-mini/mini.clue" })

local miniclue = require("mini.clue")

-- <leader>'s groups, labelled only where they have keys (the buffer's, or global ones): a filetype,
-- a figure's R script or a test file shows what it has, and a label never points at nothing. Their
-- names are here, once; the keys are set where each plugin is configured.
local GROUPS = {
  a = "Add: citations, references, inline code",
  b = "Buffer format",
  c = "Compile/run/test",
  d = "Debug",
  f = "Find commands",
  g = "Git commands",
  m = "Manuscript",
  r = "REPL",
  s = "Session",
  u = "UI",
  w = "Word documents",
}
local function leader_groups()
  local leader = vim.fn.keytrans(vim.g.mapleader or "\\")
  local out, seen = {}, {}
  for _, mode in ipairs({ "n", "x" }) do
    for _, maps in ipairs({ vim.api.nvim_get_keymap(mode), vim.api.nvim_buf_get_keymap(0, mode) }) do
      for _, m in ipairs(maps) do
        local lhs = vim.fn.keytrans(m.lhs)
        local group = vim.startswith(lhs, leader) and lhs:sub(#leader + 1, #leader + 1)
        -- (a group: a key after <leader>, and more after it; <leader>h alone is a key, not a group)
        if group and GROUPS[group] and #lhs > #leader + 1 and not seen[mode .. group] then
          seen[mode .. group] = true
          out[#out + 1] = { mode = mode, keys = "<Leader>" .. group, desc = "(" .. GROUPS[group] .. ")" }
        end
      end
    end
  end
  return out
end

miniclue.setup({
  triggers = {
    { mode = { "n", "x" }, keys = "<Leader>" },
    { mode = "n", keys = "<LocalLeader>" },
    { mode = { "n", "x" }, keys = "[" },
    { mode = { "n", "x" }, keys = "]" },
    { mode = "n", keys = "c" },
    { mode = "n", keys = "d" },
    { mode = "i", keys = "<C-x>" },
    { mode = { "n", "x" }, keys = "g" },
    { mode = { "n", "x" }, keys = "'" },
    { mode = { "n", "x" }, keys = "`" },
    { mode = { "n", "x" }, keys = '"' },
    { mode = { "i", "c" }, keys = "<C-r>" },
    { mode = "n", keys = "<C-w>" },
    { mode = { "n", "x" }, keys = "z" },
  },

  window = {
    delay = 500,
    config = { width = 50 },
  },

  clues = {
    miniclue.gen_clues.g(),
    miniclue.gen_clues.builtin_completion(),
    miniclue.gen_clues.marks(),
    miniclue.gen_clues.registers(),
    miniclue.gen_clues.windows(),
    miniclue.gen_clues.square_brackets(),
    miniclue.gen_clues.z(),
    leader_groups, -- (computed each time the window opens)
  },
})
