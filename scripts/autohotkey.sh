#!/usr/bin/env bash
# AutoHotkey の設定を Windows のユーザーディレクトリにコピーし、ログイン時に起動するよう登録する。
# WSL 上のファイルを直接参照すると、ログイン直後の WSL が起動していない間に読み込めないため、コピーを使う。
# windows/auto-hot-key/ を変更したら、このスクリプトを再実行して反映する。

# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

if ! has wslpath || ! has cmd.exe || ! has powershell.exe; then
  log "Skip: not on WSL (or Windows interop is disabled)"
  exit 0
fi
if ! ahk_exe="$(find_autohotkey)"; then
  log "Skip: AutoHotkey v2 not found (run on Windows: winget install AutoHotkey.AutoHotkey)"
  exit 0
fi

src="${DOTFILES_DIR}/windows/auto-hot-key"
dst="$(wslpath -u "$(win_env USERPROFILE)")/.dotfiles/auto-hot-key"

# 壊れた設定を配らないよう、コピーする前に構文を確認する
"${ahk_exe}" /ErrorStdOut /validate "$(wslpath -w "${src}/my_config.ahk")"

mkdir -p "${dst}/lib"
cp "${src}/my_config.ahk" "${dst}/"
cp "${src}"/lib/*.ahk "${dst}/lib/"
log "Copied: ${src} -> ${dst}"

# .ahk の関連付けに頼らず、AutoHotkey 本体にスクリプトを渡すショートカットを作る。
# 旧ショートカット（WSL 上のファイルを参照）と同じ名前なので、残っていれば上書きされる。
AHK_EXE="$(wslpath -w "${ahk_exe}")"
AHK_SCRIPT="$(wslpath -w "${dst}/my_config.ahk")"
export AHK_EXE AHK_SCRIPT
export WSLENV="${WSLENV:+${WSLENV}:}AHK_EXE:AHK_SCRIPT"
cd /mnt/c
# shellcheck disable=SC2016 # $ は PowerShell の変数
powershell.exe -NoProfile -NonInteractive -Command '
$ErrorActionPreference = "Stop"
$lnk = Join-Path ([Environment]::GetFolderPath("Startup")) "my_config.ahk.lnk"
$shortcut = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk)
$shortcut.TargetPath = $env:AHK_EXE
$shortcut.Arguments = "`"$env:AHK_SCRIPT`""
$shortcut.WorkingDirectory = Split-Path $env:AHK_SCRIPT
$shortcut.Save()

# #SingleInstance は別パスから起動したものを置き換えないので、先に止める（他の .ahk は止めない）
Get-CimInstance Win32_Process |
  Where-Object { $_.Name -like "AutoHotkey*" -and $_.CommandLine -like "*\auto-hot-key\my_config.ahk*" } |
  ForEach-Object { Stop-Process -Id $_.ProcessId -Force }
Start-Process $lnk
' </dev/null
log "Registered to Windows startup and restarted: ${AHK_SCRIPT}"
