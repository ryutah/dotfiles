#!/usr/bin/env bash
# universal-ctags をソースからビルドして /usr/local にインストールする。
# 再実行すると最新のソースで再ビルドする。

# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

src_dir="${HOME}/.local/share/ctags"
if [[ -d "${src_dir}/.git" ]]; then
  git -C "${src_dir}" pull --ff-only
else
  git clone https://github.com/universal-ctags/ctags.git "${src_dir}"
fi

cd "${src_dir}"
./autogen.sh
./configure --prefix=/usr/local
make
sudo make install
