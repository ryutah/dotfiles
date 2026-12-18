#!/usr/bin/env bash

set -eux

cd "$(dirname "$0")/.."
wd="$(pwd)"

link_safe() {
  local src="$1"
  local dst="$2"
  if [ -L "${dst}" ]; then
    rm -f "${dst}"
  elif [ -e "${dst}" ]; then
    mv "${dst}" "${dst}.bak.$(date +%Y%m%d%H%M%S)"
  fi
  ln -s "${src}" "${dst}"
}

# Antigravity (Gemini)
mkdir -p "${HOME}/.gemini/config/skills"
link_safe "${wd}/ai/shared_rules.md" "${HOME}/.gemini/config/shared_rules.md"
link_safe "${wd}/ai/gemini/GEMINI.md" "${HOME}/.gemini/config/GEMINI.md"
link_safe "${wd}/ai/gemini/skills/pr-review" "${HOME}/.gemini/config/skills/pr-review"

# Claude Code
mkdir -p "${HOME}/.claude"
link_safe "${wd}/ai/shared_rules.md" "${HOME}/.claude/shared_rules.md"
link_safe "${wd}/ai/claude/CLAUDE.md" "${HOME}/.claude/CLAUDE.md"

# ~/.claude/settings.json は既存のローカル設定（案件固有の autoMode 等）がある場合は上書きしない
if [ -e "${HOME}/.claude/settings.json" ] || [ -L "${HOME}/.claude/settings.json" ]; then
  echo "Skip: ${HOME}/.claude/settings.json already exists"
else
  ln -s "${wd}/ai/claude/settings.json" "${HOME}/.claude/settings.json"
fi
