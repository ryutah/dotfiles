# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

########################################
# Environment
########################################
# PATH の重複を自動で除去する
typeset -U path fpath

# Google Cloud SDK（asdf shims 等より優先度を低くするため先に追加する）
if [[ -d ${HOME}/.local/google-cloud-sdk ]]; then
  source ${HOME}/.local/google-cloud-sdk/path.zsh.inc
fi

# 共通の環境変数（scripts/lib.sh と共有）。~/.zshrc はこのファイルへのリンクなので実体のディレクトリから読む
source "${${(%):-%N}:A:h}/shell/env.sh"

export FZF_DEFAULT_OPTS="--height 40% --layout=reverse --border"
export FZF_DEFAULT_COMMAND="fd -H -E .git"
export EDITOR=nvim
export BAT_THEME='Visual Studio Dark+'
# to be remove before slash with <ctrl+w>
# see: https://cameong.hatenablog.com/entry/20140321/1395377298
export WORDCHARS='*?_.[]~=&;!#$%^(){}<>'
export AGY_ADC_AUTH=true
if (( $+commands[asdf] )); then
  export PYTHON3_PATH="$(asdf where python)/bin/python"
fi

########################################
# History / keybindings
########################################
setopt histignorealldups sharehistory

# Use emacs keybindings even if our EDITOR is set to vi
bindkey -e

# Keep 1000 lines of history within the shell and save it to ~/.zsh_history:
HISTSIZE=1000
SAVEHIST=1000
HISTFILE=~/.zsh_history

# fzf_select_history is open command history with fzf
fzf_select_history() {
  BUFFER=$(history -n -r 1 | fzf --no-sort +m --query "$LBUFFER" --prompt="History > ")
  CURSOR=$#BUFFER
}
zle -N fzf_select_history
bindkey '^r' fzf_select_history

########################################
# Functions / aliases
########################################
# ide is open neovim with terminal split
ide() {
  tmux split-window -v -p 30
  tmux split-window -h
  tmux select-pane -t 1
  nvim $1
}

# gitignore.io
# see: https://docs.gitignore.io/
gi() {
  curl -sLw "\n" https://www.toptal.com/developers/gitignore/api/$@
}

alias c="clear"
if (( $+commands[eza] )); then
  alias ls="eza"
elif (( $+commands[exa] )); then
  alias ls="exa"
fi
(( $+commands[batcat] )) && alias bat="batcat"
(( $+commands[fdfind] )) && alias fd="fdfind"
alias g='cd $(ghq list -p | fzf --prompt "Project > ")'
alias ..="cd .."
alias k="kubectl"
alias rm='echo "Do not use this command. You should be use trash-put(trm)"; false'
alias frm='/usr/bin/rm'
alias trm='trash-put'

if (( $+commands[podman] )); then
  alias docker=podman
  alias psql='podman container run -it --rm --net host postgres:15.2 psql'
elif (( $+commands[docker] )); then
  alias psql='docker container run -it --rm --net host postgres:15.2 psql'
fi

alias rtty='rtty run zsh -v --font "FiraCode Nerd Font" --font-size 16 -p '
alias ttyd="ttyd -B -t 'fontFamily=FiraCode Nerd Font' -t 'theme={\"background\": \"#000000\"}' -W '$SHELL'"
alias claude-auto='claude --setting-sources user,project,local'

# direnv setup
(( $+commands[direnv] )) && eval "$(direnv hook zsh)"

########################################
# Plugins (zinit)
########################################
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"
if [[ ! -f ${ZINIT_HOME}/zinit.zsh ]]; then
  print -P "%F{33}▓▒░ %F{220}Installing %F{33}DHARMA%F{220} Initiative Plugin Manager (%F{33}zdharma/zinit%F{220})…%f"
  mkdir -p "$(dirname $ZINIT_HOME)"
  git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi
source "${ZINIT_HOME}/zinit.zsh"
autoload -Uz _zinit
(( ${+_comps} )) && _comps[zinit]=_zinit

# Load a few important annexes, without Turbo
# (this is currently required for annexes)
zinit light-mode for \
  zdharma-continuum/zinit-annex-as-monitor \
  zdharma-continuum/zinit-annex-bin-gem-node \
  zdharma-continuum/zinit-annex-patch-dl \
  zdharma-continuum/zinit-annex-rust

zinit light-mode for \
  zdharma/history-search-multi-word \
  zsh-users/zsh-syntax-highlighting \
  depth=1 romkatv/powerlevel10k

# see:
#   - https://zenn.dev/xeres/articles/2021-05-05-understanding-zinit-syntax
#   - https://blog.katio.net/page/zplugin
zinit light-mode wait lucid for \
  blockf zsh-users/zsh-completions \
  atload'_zsh_autosuggest_start' zsh-users/zsh-autosuggestions

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

########################################
# Completion
########################################
zstyle ':completion:*' auto-description 'specify: %d'
zstyle ':completion:*' completer _expand _complete _correct _approximate
zstyle ':completion:*' format 'Completing %d'
zstyle ':completion:*' group-name ''
zstyle ':completion:*' menu select=long
eval "$(dircolors -b)"
zstyle ':completion:*:default' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*' list-colors ''
zstyle ':completion:*' list-prompt %SAt %p: Hit TAB for more, or the character to insert%s
zstyle ':completion:*' matcher-list '' 'm:{a-z}={A-Z}' 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=* l:|=*'
zstyle ':completion:*' select-prompt %SScrolling active: current selection at %p%s
zstyle ':completion:*' use-compctl false
zstyle ':completion:*' verbose true
zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#)*=0=01;31'
zstyle ':completion:*:kill:*' command 'ps -u $USER -o pid,%cpu,tty,cputime,cmd'

# 補完スクリプトは初回だけ生成してキャッシュする。
# ツール更新後に作り直したいときは該当ファイル（または ${my_completions} ごと）を消して再起動する。
my_completions=${HOME}/.local/share/zsh/completions
mkdir -p ${my_completions}

# _cache_completion NAME COMMAND...
# NAME コマンドがあり、キャッシュが無ければ COMMAND の出力を _NAME として保存する
_cache_completion() {
  local name=$1; shift
  (( $+commands[$name] )) || return 0
  [[ -s ${my_completions}/_${name} ]] || "$@" > ${my_completions}/_${name}
}
_cache_completion asdf    asdf completion zsh
_cache_completion gh      gh completion -s zsh
_cache_completion rustup  rustup completions zsh
_cache_completion cargo   rustup completions zsh cargo
_cache_completion kubectl kubectl completion zsh
_cache_completion kind    kind completion zsh
_cache_completion podman  podman completion zsh
_cache_completion buf     buf completion zsh
_cache_completion gibo    gibo completion zsh
_cache_completion pulumi  pulumi gen-completion zsh
unfunction _cache_completion

fpath=(${my_completions} ${fpath} ~/.zfunc)

autoload -Uz compinit
compinit

# bash 形式の補完（complete コマンド）を使うもの。compinit の後に読み込む
# see: https://qiita.com/suke_masa/items/30de029fbc973c34c202
autoload -U +X bashcompinit && bashcompinit
if [[ -d ${HOME}/.local/google-cloud-sdk ]]; then
  source ${HOME}/.local/google-cloud-sdk/completion.zsh.inc
fi
(( $+commands[terraform] )) && complete -o nospace -C "$(asdf where terraform)/bin/terraform" terraform
(( $+commands[aws_completer] )) && complete -C "${commands[aws_completer]}" aws
if (( $+commands[pack] )); then
  [[ -f ~/.pack/completion.zsh ]] || pack completion --shell zsh > /dev/null
  source ~/.pack/completion.zsh
fi

# autocomplete for gitignore.io
# see: https://docs.gitignore.io/use/advanced-command-line#oh-my-zsh
_gitignoreio_get_command_list() {
  curl -sL https://www.toptal.com/developers/gitignore/api/list | tr "," "\n"
}
_gitignoreio() {
  compset -P '*,'
  compadd -S '' `_gitignoreio_get_command_list`
}
compdef _gitignoreio gi

# tabtab source for packages
# uninstall by removing these lines
[[ -f ~/.config/tabtab/zsh/__tabtab.zsh ]] && . ~/.config/tabtab/zsh/__tabtab.zsh || true

########################################
# Local
########################################
# このマシン固有の設定（リポジトリ管理外）。共通設定を上書きできるよう必ず最後に読み込む
if [[ -r ~/.zshrc.local ]]; then
  source ~/.zshrc.local
fi
