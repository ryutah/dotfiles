#!/usr/bin/env bash

# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

link_safe "${DOTFILES_DIR}/lazygit/config.yaml" "${HOME}/.config/lazygit/config.yml"
