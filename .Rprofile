# rls (the R language server): share this session's objects (data frame columns, ...) with the
# nvim that started it (not the debugger's R: rdap sets RDAP, and its program isn't the console)
if (interactive() && nzchar(Sys.getenv("RLS_ID")) && !nzchar(Sys.getenv("RDAP")) &&
    file.exists("~/.local/share/rls/console.R")) {
  source("~/.local/share/rls/console.R")
}

options(lintr.linter_file = "~/.lintr")

if (interactive() || isatty(stdout())) {
  options(
    colorout.verbose = 0
  )
  if (require("colorout", quietly = TRUE)) {
    colorout::setOutputColors(
      index = 8, # gray
      normal = "\033[39m", # text: the terminal's own colour (palette 7 is brighter)
      number = 4, # blue
      negnum = 1, # red
      zero = 6,
      zero.limit = 1, # light blue
      infinite = 5, # pink
      string = 2, # green
      date = "\033[39m", # text
      const = 3, # yellow,
      true = 2, # green
      false = 1, # red
      warn = 3, # yellow
      stderror = 1, # red
      error = 1, # red
      verbose = FALSE
    )
  }
}
