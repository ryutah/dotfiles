#!/usr/bin/env bash

# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

version="$(curl -fsSL "https://api.github.com/repos/tsl0922/ttyd/releases/latest" | jq -r ".tag_name")"
mkdir -p "${HOME}/.local/bin"
curl -fsSL -o "${HOME}/.local/bin/ttyd" "https://github.com/tsl0922/ttyd/releases/download/${version}/ttyd.x86_64"
chmod +x "${HOME}/.local/bin/ttyd"
