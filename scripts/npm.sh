#!/usr/bin/env bash

# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

# yarn / pnpm は corepack（asdf/default-npm-packages）が提供するので、ここには書かない
npm install -g wsl-open
