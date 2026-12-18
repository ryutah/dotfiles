#!/usr/bin/env bash

# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

if has rustup; then
  rustup update
else
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- --profile default --no-modify-path -y
fi

# 既にインストール済みで最新ならスキップされる
cargo install eza fd-find bat ripgrep cargo-update
cargo install cross --git https://github.com/cross-rs/cross
