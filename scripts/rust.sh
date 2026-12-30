#!/usr/bin/env bash

# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

if has rustup; then
  rustup update
else
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- --profile default --no-modify-path -y
fi

# ビルド済みバイナリを優先して使う（ビルド時間と、ビルド用ライブラリの不足による失敗を避ける）
if ! has cargo-binstall; then
  curl --proto '=https' --tlsv1.2 -fsSL "https://github.com/cargo-bins/cargo-binstall/releases/latest/download/cargo-binstall-$(uname -m)-unknown-linux-musl.tgz" |
    tar -xz -C "${HOME}/.cargo/bin" cargo-binstall
fi

# 既にインストール済みで最新ならスキップされる
cargo binstall -y eza fd-find bat ripgrep cargo-update
cargo install cross --git https://github.com/cross-rs/cross
