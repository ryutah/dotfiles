#!/usr/bin/env bash

# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

link_safe "${DOTFILES_DIR}/gitconfig" "${HOME}/.gitconfig"
