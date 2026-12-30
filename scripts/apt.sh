#!/usr/bin/env bash

# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

packages=(
  # base / build tools
  build-essential gcc g++ make cmake pkg-config autoconf automake bison clang
  curl unzip zsh git tmux jq direnv trash-cli cloc xclip x11vnc fonts-ipafont
  apt-transport-https software-properties-common

  # libraries for building language runtimes (asdf) and native tools
  libedit-dev libssl-dev bzip2 libbz2-dev libsqlite3-dev libreadline-dev libffi-dev
  libyaml-dev libxml2-dev libseccomp-dev libjansson-dev python3-docutils
  libwayland-egl-backend-dev libfreetype6-dev libfontconfig1-dev
  libxcb-xfixes0-dev libxkbcommon-dev libwebkit2gtk-4.1-dev llvm-dev libclang-dev
  graphviz graphviz-dev
  libevent-dev libncurses-dev # tmux
  tk-dev                      # python (tkinter)

  # python
  python3-tk

  # php
  libcurl4-openssl-dev re2c libgd-dev libonig-dev libzip-dev

  # database clients
  postgresql-client postgresql-client-common libpq-dev libmysqlclient-dev pgcli

  # from third-party repositories (added below)
  gh pack-cli

  # containers
  podman
)

sudo apt-get update
sudo apt-get install -y curl software-properties-common

# GitHub CLI
curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg |
  sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg status=none
sudo chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" |
  sudo tee /etc/apt/sources.list.d/github-cli.list >/dev/null

# pack
sudo add-apt-repository -y ppa:cncf-buildpacks/pack-cli

sudo apt-get update
sudo apt-get -y upgrade
sudo apt-get install -y "${packages[@]}"
