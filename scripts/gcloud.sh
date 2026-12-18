#!/usr/bin/env bash
# Google Cloud CLI を ~/.local/google-cloud-sdk にインストールする。
# インストール済みなら何もしない（更新は `gcloud components update` で行う）。

# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

sdk_dir="${HOME}/.local/google-cloud-sdk"
if [[ -x "${sdk_dir}/bin/gcloud" ]]; then
  log "Skip: ${sdk_dir} already installed"
  exit 0
fi

log "Install Google Cloud CLI"
# 途中で中断された不完全なディレクトリが残っていれば作り直す
rm -rf "${sdk_dir}"
mkdir -p "${HOME}/.local"
curl -fsSL https://dl.google.com/dl/cloudsdk/channels/rapid/downloads/google-cloud-cli-linux-x86_64.tar.gz |
  tar -xz -C "${HOME}/.local"

"${sdk_dir}/install.sh" \
  --quiet \
  --usage-reporting false \
  --command-completion false \
  --path-update false
