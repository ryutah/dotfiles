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

# win_env NAME
# Windows 側の環境変数の値を出力する（WSL 専用）。
win_env() {
  # cmd.exe は WSL 側のカレントディレクトリを扱えず警告を出すので、Windows 側に移動して実行する
  (cd /mnt/c && cmd.exe /c "echo %$1%" </dev/null | tr -d '\r')
}

# find_autohotkey
# Windows 側の AutoHotkey v2 のパス（WSL 形式）を出力する。見つからなければ失敗する。
# インストール先は、全ユーザー用なら Program Files、ユーザー単位なら LOCALAPPDATA になる。
find_autohotkey() {
  has wslpath && has cmd.exe || return 1
  local base exe
  for base in "/mnt/c/Program Files" "$(wslpath -u "$(win_env LOCALAPPDATA)")/Programs"; do
    exe="${base}/AutoHotkey/v2/AutoHotkey64.exe"
    if [[ -f "${exe}" ]]; then
      printf '%s\n' "${exe}"
      return 0
    fi
  done
  return 1
}
