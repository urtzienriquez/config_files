#!/bin/bash
# Build zathura from source (upstream develop, which has the keyboard visual
# mode) together with the girara and pdf-poppler versions it needs, and
# install everything to ~/.local. Clones the repos into ~/Documents/GitHub on
# the first run, pulls them on later runs.
#
# Used by zathuraup (zsh/.zsh_aliases) and debian_postinstall.sh. Needs the
# build dependencies from debian_postinstall.sh, and the loader to find
# ~/.local/lib/x86_64-linux-gnu (/etc/ld.so.conf.d/local-user.conf).

set -euo pipefail

src="$HOME/Documents/GitHub"
prefix="$HOME/.local"
export PKG_CONFIG_PATH="$prefix/lib/x86_64-linux-gnu/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"
export LD_LIBRARY_PATH="$prefix/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

# build <repo> [meson options...]
build() {
	local repo=$1
	shift
	local dir="$src/$repo"
	echo "==> $repo"
	if [[ -d "$dir/.git" ]]; then
		git -C "$dir" pull --ff-only
	else
		git clone "https://github.com/pwmt/$repo.git" "$dir"
	fi
	rm -rf "$dir/build"
	meson setup "$dir/build" "$dir" --prefix="$prefix" --buildtype=release "$@"
	ninja -C "$dir/build" install
}

# order matters: zathura needs girara, the plugin needs zathura
build girara
# completions are off: bash's would go to /usr/share, outside the prefix
build zathura -Dshell-completions=disabled
build zathura-pdf-poppler

echo "✓ zathura updated successfully!"
"$prefix/bin/zathura" --version
