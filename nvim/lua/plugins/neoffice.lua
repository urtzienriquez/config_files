local dir = vim.fn.expand("~/Documents/GitHub/neoffice.nvim") --[[@as string]]
if vim.fn.isdirectory(dir) == 0 then
  return
end
vim.opt.rtp:prepend(dir)

-- set up on first use, not at startup: when anything loads neoffice (a .docx/.odt opened, its commands)
require("on_require")("neoffice", function(neoffice)
  neoffice.setup({ author = "UEU" })
end)

vim.api.nvim_create_autocmd("FileType", {
  pattern = "neoffice",
  callback = function(ev)
    local function map(lhs, cmd, desc, mode)
      vim.keymap.set(mode or "n", lhs, cmd, { buffer = ev.buf, desc = desc })
    end
    local function prompt(lhs, cmd, desc)
      map(lhs, ":" .. cmd .. " ", desc)
    end
    map("<leader>wb", "<Cmd>Neoffice pdf<CR>", "PDF now")
    map("<leader>ww", "<Cmd>Neoffice pdf auto<CR>", "PDF on every save (on/off)")
    map("<leader>w:", "<Cmd>Neoffice <CR>", "Neoffice... (pick an action)")
    map("<leader>wc", "<Cmd>Neoffice comments <CR>", "Comments panel")
    map("<leader>wa", "<Cmd>Neoffice comment <CR>", "Add comment", { "n", "x" })
    map("<leader>wr", "<Cmd>Neoffice reply <CR>", "Reply to comment")
    map("<leader>we", "<Cmd>Neoffice edit <CR>", "Edit comment")
    map("<leader>wx", "<Cmd>Neoffice resolve <CR>", "Resolve / reopen comment")
    map("<leader>wd", "<Cmd>Neoffice delete <CR>", "Delete comment")
    map("<leader>wt", "<Cmd>Neoffice track <CR>", "Track changes on/off")
    map("<leader>wj", "<Cmd>Neoffice next <CR>", "Next change")
    map("<leader>wk", "<Cmd>Neoffice prev <CR>", "Previous change")
    map("<leader>wy", "<Cmd>Neoffice accept <CR>", "Accept change (or the selected part)", { "n", "x" })
    map("<leader>wn", "<Cmd>Neoffice reject <CR>", "Reject change (or the selected part)", { "n", "x" })
    prompt("<leader>wY", "Neoffice accept all", "Accept all changes... (<CR>: everyone's; <Tab>: an author's)")
    prompt("<leader>wN", "Neoffice reject all", "Reject all changes... (<CR>: everyone's; <Tab>: an author's)")
    prompt("<leader>wl", "Neoffice changes", "List changes... (<CR>: all; <Tab>: an author's)")
    map("<leader>wh", "<Cmd>Neoffice numbers <CR>", "Heading numbers on/off")
    prompt("<leader>wm", "Manuscript merge", "Merge into the sources... (<CR>: found by itself; or a manuscript, an export)")
  end,
})
