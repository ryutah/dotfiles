# shellcheck shell=bash
# セットアップスクリプト共通のヘルパー。各スクリプトの先頭で source する。

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly DOTFILES_DIR

# shellcheck source=../shell/env.sh
. "${DOTFILES_DIR}/shell/env.sh"

log() {
  printf '\033[1;34m==>\033[0m %s\n' "$*"
}

has() {
  command -v "$1" >/dev/null 2>&1
}

# link_safe SRC DST
# DST にシンボリックリンクを張る。既に SRC を指していれば何もしない。
# DST が実ファイルなら日時付きで退避してから張る。
link_safe() {
  local src="$1"
  local dst="$2"
  if [[ -L "${dst}" && "$(readlink "${dst}")" == "${src}" ]]; then
    log "Skip: ${dst} already linked"
    return
  fi
  mkdir -p "$(dirname "${dst}")"
  if [[ -L "${dst}" ]]; then
    rm -f "${dst}"
  elif [[ -e "${dst}" ]]; then
    local backup
    backup="${dst}.bak.$(date +%Y%m%d%H%M%S)"
    mv "${dst}" "${backup}"
    log "Backup: ${dst} -> ${backup}"
  fi
  ln -s "${src}" "${dst}"
  log "Linked: ${dst} -> ${src}"
}
