#!/usr/bin/env bash

# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

src_dir="${HOME}/.local/share/win32yank"
if [[ -d "${src_dir}/.git" ]]; then
  git -C "${src_dir}" pull --ff-only
else
  git clone https://github.com/equalsraf/win32yank.git "${src_dir}"
fi

cd "${src_dir}"
cross build --target x86_64-pc-windows-gnu --release
sudo install -m 755 ./target/x86_64-pc-windows-gnu/release/win32yank.exe /usr/local/bin/
