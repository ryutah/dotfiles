#!/usr/bin/env bash

set -eu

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
if command -v agy >/dev/null 2>&1 || [ -x "${HOME}/.local/bin/agy" ]; then
  echo "Skip: agy is already installed"
else
  curl -fsSL https://antigravity.google/cli/install.sh | bash
fi

mkdir -p "${HOME}/.gemini/config/skills"
link_safe "${wd}/ai/shared_rules.md" "${HOME}/.gemini/config/shared_rules.md"
link_safe "${wd}/ai/gemini/GEMINI.md" "${HOME}/.gemini/config/GEMINI.md"
link_safe "${wd}/ai/gemini/skills/pr-review" "${HOME}/.gemini/config/skills/pr-review"

# Custom MCP Servers (github.com/ryutah/mcp-servers) for Antigravity CLI
if command -v go >/dev/null 2>&1; then
  GOPRIVATE="github.com/ryutah/*" go install github.com/ryutah/mcp-servers/cmd/gws-editor@latest
else
  echo "Skip: go not found; skipped installing gws-editor"
fi

# ~/.gemini/config/mcp_config.json は秘密情報を含むため symlink にせず実体コピー・マージで管理する
mcp_config="${HOME}/.gemini/config/mcp_config.json"
mcp_template="${wd}/ai/gemini/mcp_config.template.json"
if [ ! -e "${mcp_config}" ]; then
  cp "${mcp_template}" "${mcp_config}"
  chmod 600 "${mcp_config}"
  if command -v jq >/dev/null 2>&1 && [ -n "${GWS_EDITOR_CLIENT_ID:-}" ] && [ -n "${GWS_EDITOR_CLIENT_SECRET:-}" ]; then
    tmp_mcp="$(mktemp)"
    jq \
      --arg cid "${GWS_EDITOR_CLIENT_ID}" \
      --arg csec "${GWS_EDITOR_CLIENT_SECRET}" \
      --arg qp "${GWS_EDITOR_QUOTA_PROJECT:-}" \
      '.mcpServers["gws-editor"].env.CLIENT_ID = $cid | .mcpServers["gws-editor"].env.CLIENT_SECRET = $csec | (if $qp != "" then .mcpServers["gws-editor"].env.QUOTA_PROJECT = $qp else . end)' \
      "${mcp_config}" > "${tmp_mcp}"
    mv "${tmp_mcp}" "${mcp_config}"
    chmod 600 "${mcp_config}"
  else
    echo "Created ${mcp_config} from template. Please fill in CLIENT_ID / CLIENT_SECRET / QUOTA_PROJECT for gws-editor."
  fi
elif command -v jq >/dev/null 2>&1; then
  if jq -e '.mcpServers["gws-editor"]' "${mcp_config}" >/dev/null 2>&1; then
    echo "Skip: gws-editor is already configured in ${mcp_config}"
  else
    tmp_mcp="$(mktemp)"
    jq -s '.[0] * {mcpServers: ((.[0].mcpServers // {}) + { "gws-editor": .[1].mcpServers["gws-editor"] })}' \
      "${mcp_config}" "${mcp_template}" > "${tmp_mcp}"
    mv "${tmp_mcp}" "${mcp_config}"
    chmod 600 "${mcp_config}"
    echo "Added gws-editor template to ${mcp_config}. Please fill in CLIENT_ID / CLIENT_SECRET / QUOTA_PROJECT."
  fi
else
  echo "Skip: ${mcp_config} already exists (install jq to auto-merge gws-editor)"
fi

# Claude Code
if command -v claude >/dev/null 2>&1 || [ -x "${HOME}/.local/bin/claude" ]; then
  echo "Skip: claude is already installed"
else
  curl -fsSL https://claude.ai/install.sh | bash
fi

mkdir -p "${HOME}/.claude"
link_safe "${wd}/ai/shared_rules.md" "${HOME}/.claude/shared_rules.md"
link_safe "${wd}/ai/claude/CLAUDE.md" "${HOME}/.claude/CLAUDE.md"

# ~/.claude/settings.json は既存のローカル設定（案件固有の autoMode 等）がある場合は上書きしない
if [ -e "${HOME}/.claude/settings.json" ] || [ -L "${HOME}/.claude/settings.json" ]; then
  echo "Skip: ${HOME}/.claude/settings.json already exists"
else
  ln -s "${wd}/ai/claude/settings.json" "${HOME}/.claude/settings.json"
fi
