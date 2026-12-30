# AutoHotKey Config

AutoHotkey v2 用の設定。Emacs 風キーバインドと、Esc / Ctrl+[ での IME オフを提供する。

## Setup

設定を `%USERPROFILE%\.dotfiles\auto-hot-key` にコピーし、スタートアップフォルダのショートカットからログイン時に起動する。
WSL 上のファイルを直接参照すると、ログイン直後の WSL が起動していない間に読み込めないため、コピーを使う。

### 1. AutoHotkey v2 をインストールする

```powershell
winget install AutoHotkey.AutoHotkey
```

### 2. コピーしてスタートアップに登録する

WSL で実行する。

```sh
./scripts/autohotkey.sh
```

構文チェック、コピー、ショートカットの作成、AutoHotkey の再起動までまとめて行う。タスクトレイに AutoHotkey のアイコンが出ていれば起動している。
以前の、WSL 上のファイルを参照するショートカット（`my_config.ahk.lnk`）は上書きされる。別の名前で作っていた場合は、`Win+R` で `shell:startup` を開いて削除する。

### 設定を変更したとき

リポジトリ側のファイルを編集し、`./scripts/autohotkey.sh` を再実行する。コピー先を直接編集すると、次の実行で上書きされる。

構文チェックだけしたいときは `./scripts/check.sh` を実行する。

## Emacs 風キーバインドを無効にするアプリ

`my_config.ahk` の `GroupAdd("NoEmacs", ...)` に追加する。VS Code のように一部のキーだけ本来の動作を残したい場合は `VSCode` グループを参照。

## refs

- [Windows 10 でも「Emacs 風キーバインド」を使おう【AutoHotKey】](https://linuxfan.info/windows-emacs-keybindings)
- [Vim でノーマルモード移行時に日本語入力を無効化する](https://blog.pepo-le.com/vim-normalmode-imeoff/)

## lib

- [IME.ahk](https://github.com/k-ayaki/IMEv2.ahk)
  - see also [Autohotkey v2.0のIME制御用 関数群 IMEv2.ahk #AutoHotkey - Qiita](https://qiita.com/kenichiro_ayaki/items/d55005df2787da725c6f)
