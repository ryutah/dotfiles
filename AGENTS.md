# dotfiles

個人の開発環境（Ubuntu on WSL2 + Windows）の設定ファイルとセットアップスクリプト。

## 構成

| パス | 内容 | 状態 |
|---|---|---|
| `scripts/` | セットアップスクリプト。`init_environment.sh` が各ステップを順に実行する | 現役 |
| `shell/env.sh` | PATH・GOPATH などの共通環境変数。`zshrc` と `scripts/lib.sh` の双方が読み込む | 現役 |
| `zshrc`, `tmux.conf`, `gitconfig`, `lazygit/` | ホームにリンクして使う設定ファイル | 現役 |
| `asdf/` | asdf で入れるツール一覧（`tools`）と、言語ごとのデフォルトパッケージ | 現役 |
| `ai/` | **ホームへ配る** AI エージェントの全体設定（`~/.claude`, `~/.gemini/config`）。`scripts/ai.sh` がリンクする | 現役 |
| `wsl/` | WSL から Windows 側を呼び出すラッパー。`scripts/wsl.sh` が `~/.local/bin` にリンクする | 現役 |
| `windows/` | Windows 側の設定（AutoHotkey, Windows Terminal, WSL など） | 現役 |
| `mac/`, `linux/` | 以前の環境の設定 | 旧環境。依頼がない限り触らない |

`ai/claude/` はホームに配る全体設定で、このリポジトリで作業するための設定（この `AGENTS.md`、`CLAUDE.md`、`.claude/`）とは別物。

## 編集するとすぐに反映されるファイル

- `~/.zshrc`, `~/.tmux.conf`, `~/.gitconfig`, `~/.config/lazygit/config.yml` はこのリポジトリへのシンボリックリンク。
- 壊すと次に開くシェルや次回ログインに影響するため、変更後は必ず下記の確認を行う。
- `windows/auto-hot-key/` はリンクではなく Windows 側へのコピーなので、変更後に `scripts/autohotkey.sh` を実行するまで反映されない。

## 規約

- **セットアップスクリプト**
  - `scripts/lib.sh` を source する（`set -euo pipefail`、`DOTFILES_DIR`、`has`、`log`、`link_safe` を提供）。
  - 設定ファイルは `link_safe SRC DST` でリンクする（リンク済みなら何もせず、既存の実ファイルは退避する）。
  - 再実行しても安全に作る（インストール済みならスキップする）。
  - 新しいステップは `init_environment.sh` の `steps` に登録する。
- **ツールの追加**: 追加先の選び方は `.claude/skills/add-tool/SKILL.md` を参照する。
- **環境変数・PATH**: `shell/env.sh` に追加し、`zshrc` やスクリプトに直接書かない。
- **zsh の補完**: `zshrc` の `_cache_completion` に 1 行追加する。bash 形式の補完（`complete`）は `bashcompinit` の後に書く。
- **コミットメッセージ**: Conventional Commits 形式にする（例: `feat(zshrc): ...`, `refactor(windows): ...`, `chore: ...`）。

## 確認方法

```sh
./scripts/check.sh   # bash -n, shellcheck, zsh -n, tmux, JSON, AutoHotkey /validate
```

- **セットアップスクリプトを動かして試す**: `HOME` をダミーディレクトリに差し替えて実行する（例: `HOME=$(mktemp -d) ./scripts/init_environment.sh tmux git`）。ただし `autohotkey` ステップは `HOME` を差し替えても実際の Windows 側を変更するので、この方法では試さない。
- **zshrc を変更したとき**: 変更前後で対話シェルの状態（エイリアス、`$_comps`、PATH）を比べる。p10k などが端末を必要とするので、`script -qc 'zsh -ic "..."' /dev/null` 経由で起動する。
- **AutoHotkey**: キー操作の動作確認はエージェントにはできない。変更後はユーザーに確認してもらう。

## 禁止・注意

- 実際の `$HOME` に対して `init_environment.sh`、apt、sudo、各種インストーラーを、ユーザーの依頼なしに実行しない。
- `windows/windows_terminal_settings.json` は Windows Terminal の実際の設定からコピーして同期しているため、作業中にユーザーの同期による差分が入ることがある。作業に関係ない差分をコミットに混ぜない（`git add -A` を使わず、ファイルを指定して add する）。
- `~/.gemini/config/mcp_config.json` には秘密情報が入る。リポジトリには `ai/gemini/mcp_config.template.json` だけを置き、実際の値はコミットしない。
- `windows/auto-hot-key/lib/IME.ahk` は外部ライブラリをそのまま取り込んだものなので、編集しない。
