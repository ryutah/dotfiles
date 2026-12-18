# shellcheck shell=sh
# zshrc とセットアップスクリプト（scripts/lib.sh）の双方から読み込む共通の環境変数。
# ツールの配置先はここだけで管理する。

export ASDF_DATA_DIR="${HOME}/.asdf"
export GOPATH="${HOME}/.local/go"
export GOBIN="${GOPATH}/bin"
export PNPM_HOME="${HOME}/.local/share/pnpm"

# 後に書いたものほど優先される（常に先頭へ追加する。zsh では typeset -U で重複が除かれる）
for _dir in \
  "${ASDF_DATA_DIR}/shims" \
  "${HOME}/.krew/bin" \
  "${HOME}/.cargo/bin" \
  "${GOBIN}" \
  "${PNPM_HOME}" \
  "${HOME}/.local/bin"; do
  PATH="${_dir}:${PATH}"
done
unset _dir
export PATH
