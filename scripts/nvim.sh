#!/usr/bin/env bash
# Neovim の設定リポジトリを取得する（リンクは neovim_setting 側で行う）。

# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

dst="${HOME}/projects/github.com/ryutah/neovim_setting"
if [[ -d "${dst}/.git" ]]; then
  log "Skip: ${dst} already exists"
else
  git clone https://github.com/ryutah/neovim_setting.git "${dst}"
fi
