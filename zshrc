## Path
CONFIG_PATH=$HOME/.config
PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"
FPATH="/opt/homebrew/share/zsh/site-functions:${FPATH}"
export EDITOR=nvim

## Brew
eval "$(/opt/homebrew/bin/brew shellenv)"

## OMZ
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME='simple'
plugins=(git tmux)
ZSH_TMUX_AUTOSTART=true
source $ZSH/oh-my-zsh.sh

## Alias
alias vi='nvim'
alias rm='trash'
alias ls="${aliases[ls]}"
alias ll='ls -lah'
alias l='ls -h'
alias python='python3'
cd() { builtin cd "$@"; l; }

update() {
  brew update
  brew upgrade --greedy --no-ask
  brew cleanup

  ~/.tmux/plugins/tpm/bin/update_plugins all

  omz update
}

mkvenv() {
  python -m venv $CONFIG_PATH/venv/$1
  source $CONFIG_PATH/venv/$1/bin/activate
}

venv() {
  source $CONFIG_PATH/venv/$1/bin/activate
}

x() {
  echo $(($1))
}
