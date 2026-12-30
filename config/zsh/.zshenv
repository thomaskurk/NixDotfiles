export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_CACHE_HOME="$HOME/.cache"

export ZDOTDIR="$XDG_CONFIG_HOME/zsh"

mkdir -p "$XDG_STATE_HOME/zsh" "$XDG_CACHE_HOME/zsh/zcompcache"
export ZSH_COMPDUMP="$XDG_STATE_HOME/zsh/.zcompdump-$HOST"
