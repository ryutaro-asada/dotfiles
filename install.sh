#!/usr/bin/env bash
# Symlink the configs in this repo into place. Safe to re-run.
# Secrets and machine-local shell settings go in ~/.zshrc.local, which is not tracked here.
set -eu

DOTFILES="$(cd "$(dirname "$0")" && pwd)"

link() {
	local src="$DOTFILES/$1" dst="$2"
	if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
		echo "ok      $dst"
		return
	fi
	mkdir -p "$(dirname "$dst")"
	if [[ -e "$dst" || -L "$dst" ]]; then
		mv "$dst" "$dst.bak"
		echo "backup  $dst -> $dst.bak"
	fi
	ln -s "$src" "$dst"
	echo "linked  $dst -> $src"
}

link nvim ~/.config/nvim
link wezterm ~/.config/wezterm
# Only the config file: ~/.config/herdr also holds sockets, logs and session state.
link herdr/config.toml ~/.config/herdr/config.toml
link git/config ~/.config/git/config
link zsh/.zshrc ~/.zshrc
