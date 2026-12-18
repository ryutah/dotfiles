#!/usr/bin/env bash

# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

pip install aider-install
aider-install
