# Windows

Windows 側の設定ファイル。AutoHotkey 以外は WSL 側のセットアップスクリプトでは配置しないので、手動で配置する。

| ファイル | 配置先 | 配置方法 |
|---|---|---|
| `auto-hot-key/` | `%USERPROFILE%\.dotfiles\auto-hot-key` | `scripts/autohotkey.sh` でコピーする（[`auto-hot-key/README.md`](auto-hot-key/README.md) を参照） |
| `windows_terminal_settings.json` | `%LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json` | コピーする（下記参照） |
| `wslconfig` | `%USERPROFILE%\.wslconfig` | コピーし、PowerShell で `wsl --shutdown` して WSL を再起動する |
| `wsl.conf` | WSL 内の `/etc/wsl.conf` | `sudo cp windows/wsl.conf /etc/wsl.conf` の後、`wsl --shutdown` で再起動する |
| `alacritty.yml`, `config/fish/` | - | 現在は使っていない（旧設定） |

## Windows Terminal の設定

Windows Terminal は、設定画面で変更すると `settings.json` を自分で書き換える。リンクではなくコピーで管理しているので、設定を変えたら次のように同期する。

```sh
# Windows Terminal の設定をリポジトリへ取り込む（WSL から）
cp /mnt/c/Users/<user>/AppData/Local/Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json \
  windows/windows_terminal_settings.json
```

## Other Tools

- [Docker Desktop](https://www.docker.com/products/docker-desktop/)
- [AutoHotKey](https://www.autohotkey.com/)
- [Visual Studio Code](https://code.visualstudio.com/)
