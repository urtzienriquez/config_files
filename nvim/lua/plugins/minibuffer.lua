vim.g.minibuffer = {
  dynamic_window_resize = false,
  cmd = { autotrigger = true },
}

vim.pack.add({ "https://github.com/simifalaye/minibuffer.nvim" })

vim.ui.input = require("minibuffer.builtin.ui_input")

-- Workaround for the window staying tall after <Esc>:  
-- force cmdheight back to 1 when leaving the cmdline.  
vim.api.nvim_create_autocmd("CmdlineLeave", {  
  callback = function()  
    if vim.o.cmdheight ~= 1 then  
      vim.o.cmdheight = 1  
    end  
  end,  
})
