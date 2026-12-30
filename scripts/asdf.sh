#!/usr/bin/env bash
# asdf 本体と、asdf/tools に列挙したツールをインストールする。

# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

ASDF_VERSION="v0.18.1"

install_asdf() {
  if has asdf; then
    log "Skip: asdf is already installed ($(asdf --version))"
    return
  fi
  local arch
  case "$(uname -m)" in
    x86_64) arch=amd64 ;;
    aarch64 | arm64) arch=arm64 ;;
    *) echo "Unsupported arch: $(uname -m)" >&2; return 1 ;;
  esac
  log "Install asdf ${ASDF_VERSION}"
  mkdir -p "${HOME}/.local/bin"
  curl -fsSL "https://github.com/asdf-vm/asdf/releases/download/${ASDF_VERSION}/asdf-${ASDF_VERSION}-linux-${arch}.tar.gz" |
    tar -xz -C "${HOME}/.local/bin" asdf
}

# python の latest は一覧の末尾にある free-threaded 版（3.x.yt）に解決されるため、通常版の最新を選ぶ
latest_python() {
  asdf list all python | grep -E '^[0-9]+(\.[0-9]+)+$' | tail -n 1
}

install_tools() {
  local installed_plugins
  installed_plugins="$(asdf plugin list 2>/dev/null || true)"

  local name version url
  # asdf や plugin のスクリプトに tools ファイルを stdin として渡さないよう fd 3 から読む
  while read -r -u 3 name version url; do
    [[ -z "${name}" || "${name}" == \#* ]] && continue

    if grep -qxF "${name}" <<<"${installed_plugins}"; then
      log "Skip: asdf plugin ${name} already added"
    else
      # url が空なら asdf のショートネームリポジトリから取得される
      # shellcheck disable=SC2086
      asdf plugin add "${name}" ${url}
    fi
    if [[ "${name}" == python && "${version}" == latest ]]; then
      version="$(latest_python)"
    fi
    asdf install "${name}" "${version}"
    asdf set -u "${name}" "${version}"
  done 3<"${DOTFILES_DIR}/asdf/tools"
}

link_safe "${DOTFILES_DIR}/asdf/default-npm-packages" "${HOME}/.default-npm-packages"
link_safe "${DOTFILES_DIR}/asdf/default-python-packages" "${HOME}/.default-python-packages"
install_asdf
install_tools
