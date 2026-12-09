#!/bin/bash
real=$(realpath "$0")
path=$(dirname "$real")

function link_file {
    src="$path/$1"
    dest="$2"
    ln -s -f "$src" "$dest"
}

mkdir -p ~/.local/bin
mkdir -p ~/.config/venv

link_file zshrc ~/.zshrc
link_file tmux.conf ~/.tmux.conf
link_file docks/run.sh ~/.local/bin/docks

if [[ $(uname -s) == Darwin ]]; then
    export PATH="$HOME/.local/bin:$PATH"

    if ! command -v brew >/dev/null; then
        if [[ -x /opt/homebrew/bin/brew ]]; then
            eval "$(/opt/homebrew/bin/brew shellenv)"
        elif [[ -x /usr/local/bin/brew ]]; then
            eval "$(/usr/local/bin/brew shellenv)"
        fi
    fi

    if ! command -v ffmpeg >/dev/null || ! command -v ffprobe >/dev/null; then
        brew install ffmpeg || exit 1
    fi
    if ! command -v makelive >/dev/null; then
        if ! command -v uv >/dev/null; then
            brew install uv || exit 1
        fi
        uv tool install --python 3.12 makelive || exit 1
    fi

    link_file mklive ~/.local/bin/mklive || exit 1
fi
