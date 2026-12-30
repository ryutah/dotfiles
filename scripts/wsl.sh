#!/usr/bin/env bash
# WSL から Windows 側を使うための設定（既定ブラウザの起動、Windows のホームへのリンク）。

# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

if ! has wslpath || ! has cmd.exe; then
  log "Skip: not on WSL (or Windows interop is disabled)"
  exit 0
fi

# wslu（wslview）は Ubuntu 26.04 の apt にないため、xdg-open を自前のラッパーで提供する
link_safe "${DOTFILES_DIR}/wsl/xdg-open.sh" "${HOME}/.local/bin/xdg-open"

link_safe "$(wslpath -u "$(win_env USERPROFILE)")" "${HOME}/winhost"
