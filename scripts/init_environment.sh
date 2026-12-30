#!/usr/bin/env bash
# 開発環境を一括セットアップする。
#
# 使い方:
#   ./init_environment.sh                 # 全ステップを順に実行
#   ./init_environment.sh --from gcloud   # 指定ステップから再開
#   ./init_environment.sh tmux git        # 指定ステップだけ実行
#
# 各ステップは再実行しても安全なように作ってある。

# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

steps=(
  apt
  wsl
  autohotkey
  zsh
  asdf
  rust
  tmux
  git
  nvim
  npm
  gcloud
  ctags
  rtty
  ngrok
  lazygit
  ai
  # 必要になったら有効化する
  # ttyd
  # win32yank
)

run_step() {
  log "[step] $1"
  bash "${DOTFILES_DIR}/scripts/$1.sh"
}

case "${1:-}" in
  "")
    selected=("${steps[@]}")
    ;;
  --from)
    selected=()
    found=false
    for step in "${steps[@]}"; do
      [[ "${step}" == "${2:?--from requires a step name}" ]] && found=true
      ${found} && selected+=("${step}")
    done
    ${found} || { echo "Unknown step: $2" >&2; exit 1; }
    ;;
  *)
    selected=("$@")
    ;;
esac

for step in "${selected[@]}"; do
  [[ -f "${DOTFILES_DIR}/scripts/${step}.sh" ]] || { echo "Unknown step: ${step}" >&2; exit 1; }
done

for step in "${selected[@]}"; do
  run_step "${step}" || {
    echo "Failed at step '${step}'. Fix it and resume with: $0 --from ${step}" >&2
    exit 1
  }
done
log "Done"
