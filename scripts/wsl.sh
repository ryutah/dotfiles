#!/usr/bin/env bash

# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

sudo apt-get update
sudo apt-get install -y wslu
