#!/usr/bin/env bash
# URL やファイルを Windows 側の既定アプリで開く（~/.local/bin/xdg-open としてリンクされる）。

set -euo pipefail

target="${1:?usage: xdg-open <file|directory|url>}"
if [[ -e "${target}" ]]; then
  target="$(wslpath -w "$(readlink -f "${target}")")"
fi

# PowerShell や cmd.exe を経由すると URL 中の & や $ が解釈されるため、rundll32 に直接渡す
exec rundll32.exe url.dll,FileProtocolHandler "${target}"
