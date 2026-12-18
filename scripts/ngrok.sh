#!/usr/bin/env bash
# see https://ngrok.com/

# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

curl -fsSL https://ngrok-agent.s3.amazonaws.com/ngrok.asc |
  sudo tee /etc/apt/trusted.gpg.d/ngrok.asc >/dev/null
echo "deb https://ngrok-agent.s3.amazonaws.com buster main" |
  sudo tee /etc/apt/sources.list.d/ngrok.list >/dev/null
sudo apt-get update
sudo apt-get install -y ngrok
