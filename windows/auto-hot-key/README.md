# AutoHotKey Config

AutoHotkey v2 用の設定。Emacs 風キーバインドと、Esc / Ctrl+[ での IME オフを提供する。

## Setup

Windows のスタートアップフォルダに `my_config.ahk` へのショートカットを置き、ログイン時に自動で起動させる。
ショートカットは WSL 上のリポジトリのファイルを直接指すので、リポジトリを更新して Reload すればそのまま反映される。

### 1. AutoHotkey v2 をインストールする

```powershell
winget install AutoHotkey.AutoHotkey
```

インストーラーが `.ahk` を AutoHotkey に関連付けるので、`.ahk` ファイルやそのショートカットをダブルクリックするだけで起動できる。

### 2. `my_config.ahk` の Windows 側のパスを調べる

WSL で次を実行すると、Windows から見たパス（`\\wsl.localhost\<ディストリビューション名>\...`）が表示される。

```sh
wslpath -w ~/projects/github.com/ryutah/dotfiles/windows/auto-hot-key/my_config.ahk
```

### 3. スタートアップフォルダにショートカットを作る

どちらか一方の方法で作る。

#### PowerShell で作る

`$target` を手順 2 で調べたパスに書き換えて実行する。

```powershell
$target = "\\wsl.localhost\Ubuntu-24.04\home\<user>\projects\github.com\ryutah\dotfiles\windows\auto-hot-key\my_config.ahk"
$lnk = Join-Path ([Environment]::GetFolderPath('Startup')) 'my_config.ahk.lnk'
$shell = New-Object -ComObject WScript.Shell
$shortcut = $shell.CreateShortcut($lnk)
$shortcut.TargetPath = $target
$shortcut.WorkingDirectory = Split-Path $target
$shortcut.Save()
```

#### エクスプローラーで作る

1. `Win+R` で `shell:startup` を開く（`C:\Users\<user>\AppData\Roaming\Microsoft\Windows\Start Menu\Programs\Startup`）
2. 空いている所を右クリックし、「新規作成」→「ショートカット」を選ぶ
3. 「項目の場所」に手順 2 で調べたパスを入力し、名前を `my_config.ahk` にして完了する

### 4. 起動する

作ったショートカットをダブルクリックするか、Windows に再ログインする。タスクトレイに AutoHotkey のアイコンが出ていれば起動している。

### 設定を変更したとき

タスクトレイの AutoHotkey アイコンを右クリックし、「Reload Script」を選ぶ。

構文チェックだけしたいときは、WSL でこのディレクトリに移動して次を実行する（スクリプトは起動しない）。エラーがなければ何も表示されない。

```sh
"/mnt/c/Program Files/AutoHotkey/v2/AutoHotkey64.exe" /ErrorStdOut /validate "$(wslpath -w my_config.ahk)"
```

### 注意

- ショートカットは WSL 上のファイルを指しているため、ログイン直後に WSL が起動していないと、読み込みに少し時間がかかることがある。
- ディストリビューション名（例: `Ubuntu-24.04`）が変わった場合は、ショートカットを作り直す。現在の名前は PowerShell で `wsl -l` を実行すると確認できる。

## Emacs 風キーバインドを無効にするアプリ

`my_config.ahk` の `GroupAdd("NoEmacs", ...)` に追加する。VS Code のように一部のキーだけ本来の動作を残したい場合は `VSCode` グループを参照。

## refs

- [Windows 10 でも「Emacs 風キーバインド」を使おう【AutoHotKey】](https://linuxfan.info/windows-emacs-keybindings)
- [Vim でノーマルモード移行時に日本語入力を無効化する](https://blog.pepo-le.com/vim-normalmode-imeoff/)

## lib

- [IME.ahk](https://github.com/k-ayaki/IMEv2.ahk)
  - see also [Autohotkey v2.0のIME制御用 関数群 IMEv2.ahk #AutoHotkey - Qiita](https://qiita.com/kenichiro_ayaki/items/d55005df2787da725c6f)
