# dotfiles

My setup scripts

## Prerequire

### install github cli tool

[GitHub CLI | Take GitHub to the command line](https://cli.github.com)

## Setup

```sh
./scripts/init_environment.sh                 # 全ステップを順に実行
./scripts/init_environment.sh --from gcloud   # 途中で失敗したステップから再開
./scripts/init_environment.sh tmux git        # 指定したステップだけ実行
```

- 各ステップは `scripts/<step>.sh` で、再実行しても安全なように作ってある。ただし `asdf` / `rust` ステップは再実行すると各ツールを最新版へ更新する。
- 設定ファイルは `scripts/lib.sh` の `link_safe` でシンボリックリンクを張る。既存の実ファイルは `*.bak.<日時>` に退避される。
- PATH や GOPATH などの共通環境変数は `shell/env.sh` で管理し、`zshrc` とセットアップスクリプトの双方から読み込む。
- asdf で入れるツールは `asdf/tools` に列挙する。

## Check

```sh
./scripts/check.sh   # シェルスクリプト・zshrc・tmux.conf・JSON・AutoHotkey を静的にチェックする（何もインストールしない）
```

AI エージェント向けの作業ルールは `AGENTS.md` にまとめている。
