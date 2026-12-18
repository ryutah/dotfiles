@[shared_rules](./shared_rules.md)

# Global MCP Servers

- `drive` MCP サーバー（Google Drive API）がグローバル設定（`~/.gemini/config/mcp_config.json`）で構成されている。
- 起動タイミングやリモート接続の非同期処理により、システムプロンプトの `<mcp_servers>` 一覧に `drive` が表示されていない場合でも、`drive` MCP は利用可能である。
- Google Drive / Docs / Sheets / Slides のファイルを扱う際は、「MCP が読み込まれていない」と判断せず、`~/.gemini/antigravity-cli/mcp/drive/` 配下のツールスキーマを `read_file` で確認したうえで、`call_mcp_tool(ServerName="drive", ...)` を呼び出すこと。
