# AutoHotKey Config

AutoHotkey v2 用の設定。Emacs 風キーバインドと、Esc / Ctrl+[ での IME オフを提供する。

## Setup

1. AutoHotkey v2 をインストールする（例: `winget install AutoHotkey.AutoHotkey`）
2. `Win+R` → `shell:startup` でスタートアップフォルダを開き、`my_config.ahk` へのショートカットを置く
   - WSL 上のリポジトリを直接指してよい（例: `\\wsl.localhost\Ubuntu-24.04\home\<user>\projects\github.com\ryutah\dotfiles\windows\auto-hot-key\my_config.ahk`）
3. 設定を変えたらタスクトレイのアイコンから Reload する

構文チェックだけしたいときは、WSL から次のように実行できる（スクリプトは起動しない）。

```sh
"/mnt/c/Program Files/AutoHotkey/v2/AutoHotkey64.exe" /ErrorStdOut /validate "$(wslpath -w my_config.ahk)"
```

## Emacs 風キーバインドを無効にするアプリ

`my_config.ahk` の `GroupAdd("NoEmacs", ...)` に追加する。VS Code のように一部のキーだけ本来の動作を残したい場合は `VSCode` グループを参照。

## refs

- [Windows 10 でも「Emacs 風キーバインド」を使おう【AutoHotKey】](https://linuxfan.info/windows-emacs-keybindings)
- [Vim でノーマルモード移行時に日本語入力を無効化する](https://blog.pepo-le.com/vim-normalmode-imeoff/)

## lib

- [IME.ahk](https://github.com/k-ayaki/IMEv2.ahk)
  - see also [Autohotkey v2.0のIME制御用 関数群 IMEv2.ahk #AutoHotkey - Qiita](https://qiita.com/kenichiro_ayaki/items/d55005df2787da725c6f)
