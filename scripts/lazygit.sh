#!/usr/bin/env bash

# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

go install github.com/jesseduffield/lazygit@latest
link_safe "${DOTFILES_DIR}/lazygit/config.yaml" "${HOME}/.config/lazygit/config.yml"
