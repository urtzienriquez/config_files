# /etc/zsh/zshenv: system-wide .zshenv file for zsh(1).
#
# This file is sourced on all invocations of the shell.
# If the -f flag is present or if the NO_RCS option is
# set within this file, all other initialization files
# are skipped.
#
# This file should contain commands to set the command
# search path, plus other important environment variables.
# This file should not contain commands that produce
# output or assume the shell is attached to a tty.
#
# Global Order: zshenv, zprofile, zshrc, zlogin

ZDOTDIR=~/.config/zsh

# Neovim's :! runs a non-interactive zsh that skips .zshrc: give it the aliases
# (NVIM_ZSH_ALIASES is set in ~/.config/nvim/lua/options.lua)
if [[ ! -o interactive && -n $NVIM_ZSH_ALIASES ]]; then
  source "$ZDOTDIR/.zsh_aliases"
fi
