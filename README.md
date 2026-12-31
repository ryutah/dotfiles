# dotfiles

Ubuntu on WSL2 と Windows の開発環境の設定ファイル・セットアップスクリプト。

各ディレクトリの役割は [`AGENTS.md`](AGENTS.md) の「構成」を参照。Windows 側の設定は [`windows/README.md`](windows/README.md) を参照。

## 前提

- Ubuntu on WSL2（sudo を使える）
- git
- リポジトリは `~/projects/github.com/ryutah/dotfiles` に clone する（ghq の root）

```sh
git clone https://github.com/ryutah/dotfiles.git ~/projects/github.com/ryutah/dotfiles
```

## セットアップ

```sh
./scripts/init_environment.sh                 # 全ステップを順に実行
./scripts/init_environment.sh --from gcloud   # 途中で失敗したステップから再開
./scripts/init_environment.sh tmux git        # 指定したステップだけ実行
```

- 実行するステップとその順番は `scripts/init_environment.sh` の `steps` を参照。各ステップの中身は `scripts/<step>.sh`。
- 各ステップは再実行しても安全なように作ってある。ただし `asdf` / `rust` ステップは、再実行すると各ツールを最新版へ更新する。
- 設定ファイルは `scripts/lib.sh` の `link_safe` でシンボリックリンクを張る。既存の実ファイルは `*.bak.<日時>` に退避される。
- PATH や GOPATH などの共通環境変数は `shell/env.sh` で管理し、`zshrc` とセットアップスクリプトの双方から読み込む。
- マシン固有のシェル設定は `~/.zshrc.local`（リポジトリ管理外）に書く。存在すれば `zshrc` の最後に読み込まれる。
- asdf で入れるツールは `asdf/tools` に列挙する。

### 手動で行うこと

- **`ai` ステップの前に `gh auth login` を済ませる**: `ai` ステップは非公開リポジトリ（`github.com/ryutah/mcp-servers`）から `go install` するため、GitHub の認証が必要。gh は `apt` ステップで入る。失敗したら、認証後に `--from ai` で再開する。
- **Antigravity の gws-editor MCP の認証情報**: `ai` ステップの実行前に `GWS_EDITOR_CLIENT_ID` / `GWS_EDITOR_CLIENT_SECRET`（必要なら `GWS_EDITOR_QUOTA_PROJECT`）を環境変数に設定しておくと、`~/.gemini/config/mcp_config.json` に書き込まれる。設定しなかった場合は、生成されたファイルを直接編集する。このファイルは秘密情報を含むためリポジトリでは管理しない。
- **ログインシェルを zsh にする**: `chsh -s "$(command -v zsh)"`
- **プロンプトの設定**: 初回起動時に powerlevel10k の設定ウィザードが起動する（後から `p10k configure` で変更できる）。
- **Windows 側の設定**: [`windows/README.md`](windows/README.md) を参照。

## チェック

```sh
./scripts/check.sh   # シェルスクリプト・zshrc・tmux.conf・JSON・AutoHotkey を静的にチェックする（何もインストールしない）
```

## AI エージェント

- `ai/` は、ホームに配る AI エージェントの全体設定（`~/.claude`, `~/.gemini/config`）。`scripts/ai.sh` がリンクする。
- このリポジトリで作業するときのルールは [`AGENTS.md`](AGENTS.md) にまとめている（Claude Code は `CLAUDE.md` 経由で読み込む）。
