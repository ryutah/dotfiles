#!/usr/bin/env bash
# リポジトリ内の設定ファイル・スクリプトを静的にチェックする（何もインストール・変更しない）。
# 使えないツールのチェックは SKIP として扱い、失敗にはしない。
#
# 使い方: ./scripts/check.sh

set -uo pipefail

cd "$(dirname "$0")/.." || exit 1

failed=0
pass() { printf '\033[32mPASS\033[0m %s\n' "$1"; }
fail() { printf '\033[31mFAIL\033[0m %s\n' "$1"; failed=1; }
skip() { printf '\033[33mSKIP\033[0m %s\n' "$1"; }
check() {
  local name="$1"; shift
  if "$@"; then pass "${name}"; else fail "${name}"; fi
}

mapfile -t shell_scripts < <(git ls-files 'scripts/*.sh' 'shell/*.sh' 'wsl/*.sh')

# --- シェルスクリプト ---
syntax_ok=true
for f in "${shell_scripts[@]}"; do
  bash -n "${f}" || syntax_ok=false
done
check "bash -n (${#shell_scripts[@]} files)" "${syntax_ok}"

if command -v shellcheck >/dev/null 2>&1; then
  check "shellcheck" shellcheck -x -P scripts "${shell_scripts[@]}"
elif command -v uvx >/dev/null 2>&1; then
  check "shellcheck (uvx)" uvx --quiet --from shellcheck-py shellcheck -x -P scripts "${shell_scripts[@]}"
else
  skip "shellcheck (shellcheck / uvx not found)"
fi

# --- zsh ---
if command -v zsh >/dev/null 2>&1; then
  check "zsh -n zshrc" zsh -n zshrc
else
  skip "zsh -n zshrc (zsh not found)"
fi

# --- tmux ---
if command -v tmux >/dev/null 2>&1; then
  # 設定エラーでも終了コードが 0 になるため、エラー出力の有無で判定する
  # shellcheck disable=SC2329 # check 経由で呼び出す
  tmux_check() {
    local out
    out="$(tmux -L "dotfiles-check-$$" -f /dev/null start-server \; source-file -n tmux.conf \; kill-server 2>&1)"
    [[ -z "${out}" ]] || { echo "${out}"; return 1; }
  }
  check "tmux.conf" tmux_check
else
  skip "tmux.conf (tmux not found)"
fi

# --- JSON ---
if command -v jq >/dev/null 2>&1; then
  json_ok=true
  while read -r f; do
    jq empty "${f}" || json_ok=false
  done < <(git ls-files '*.json' ':!:mac/*' ':!:linux/*')
  check "json" "${json_ok}"
else
  skip "json (jq not found)"
fi

# --- AutoHotkey（WSL から Windows 側の AutoHotkey で検証） ---
ahk="/mnt/c/Program Files/AutoHotkey/v2/AutoHotkey64.exe"
if [[ -x "${ahk}" ]] && command -v wslpath >/dev/null 2>&1; then
  check "AutoHotkey /validate" "${ahk}" /ErrorStdOut /validate "$(wslpath -w windows/auto-hot-key/my_config.ahk)"
else
  skip "AutoHotkey /validate (not on WSL or AutoHotkey v2 not installed)"
fi

exit "${failed}"
