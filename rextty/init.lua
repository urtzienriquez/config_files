rextty.opt.shell = "/usr/bin/zsh"
rextty.opt.notify_desktop = false

rextty.autocmd.set("theme_changed", function(args)
  rextty.color.set("cursor", "#66ff00")
  rextty.color.set("cursor_text", "#000000")
end)
