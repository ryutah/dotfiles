---
name: add-tool
description: >-
  Use when the user asks to add (or remove) a CLI tool, language runtime,
  package, shell completion, or config file to this dotfiles repo's setup —
  e.g. "○○ を入れたい", "セットアップに追加して", "補完を有効にして".
  Decides where the tool belongs (apt / asdf / cargo / go / npm / python /
  standalone script) and updates every place that must change together.
---

# ツールをセットアップに追加する

## 1. 追加先を決める

上から順に、最初に当てはまるものを選ぶ。

| 種類 | 追加先 | 備考 |
|---|---|---|
| asdf のプラグインがある CLI・言語ランタイム | `asdf/tools` | 書式は `<plugin名> <version> [plugin URL]`。ショートネームのリポジトリにないプラグインは URL を書く |
| ビルド用ライブラリ・OS 寄りのツール | `scripts/apt.sh` の `packages` | 用途ごとのコメントの下に入れる。サードパーティのリポジトリが必要なら、リポジトリ追加の処理もこのスクリプトに書く |
| Rust 製 CLI（crates.io） | `scripts/rust.sh` の `cargo binstall` | ビルド済みバイナリがなければソースからビルドされる |
| Node のグローバル CLI | `asdf/default-npm-packages` | nodejs をインストールするたびに入る。asdf の nodejs と関係なく常に必要なものだけ `scripts/npm.sh` に書く |
| Python 製 CLI | `asdf/default-python-packages` | |
| Go 製 CLI | `go install ...@latest` を行うスクリプト | `scripts/rtty.sh` が例 |
| 上記以外（公式インストーラー・バイナリ配布） | 新しい `scripts/<name>.sh` | 下の雛形を使う |

## 2. 新しいスクリプトを作る場合

```bash
#!/usr/bin/env bash

# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

if has <command>; then
  log "Skip: <command> is already installed"
  exit 0
fi

# インストール処理（~/.local/bin など、ユーザー領域に入れるのを優先する）
```

- `chmod +x` を付ける。
- `scripts/init_environment.sh` の `steps` に、依存関係を満たす位置で登録する（例: go が必要なら `asdf` より後）。
- 再実行しても安全に作る（インストール済みならスキップする）。

## 3. 一緒に変更するもの

- **設定ファイルがある場合**: リポジトリに置き、該当スクリプトで `link_safe "${DOTFILES_DIR}/<file>" "${HOME}/<dst>"` を使ってリンクする。
- **zsh の補完**
  - 補完スクリプトを出力するコマンドがあるなら、`zshrc` の `_cache_completion` の並びに 1 行追加する（例: `_cache_completion foo foo completion zsh`）。
  - bash 形式（`complete -C`）しかないなら、`bashcompinit` より後の行に追加する。
- **PATH や環境変数が必要な場合**: `shell/env.sh` に追加する（`zshrc` に直接書かない）。
- **エイリアス**: コマンドがない環境でも壊れないよう、`(( $+commands[foo] )) && alias ...` の形で `zshrc` に追加する。

## 4. 確認する

1. `./scripts/check.sh` を実行し、すべて PASS になることを確認する。
2. リンクを張るスクリプトは、ダミーの HOME で 2 回実行し、2 回目がスキップになることを確認する。
   ```sh
   HOME=$(mktemp -d) ./scripts/init_environment.sh <step>
   ```
3. 実際のインストール（apt、sudo、ネットワークからの取得）は、ユーザーの依頼がない限り実行しない。代わりに、実行するコマンドをユーザーに伝える。
