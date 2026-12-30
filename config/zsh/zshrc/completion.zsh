autoload -Uz compinit
compinit -d "$ZSH_COMPDUMP"

zstyle ':completion:*' menu select=2
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$XDG_CACHE_HOME/zsh/zcompcache"

zstyle ':completion:*' matcher-list \
  'm:{a-zA-Z}={A-Za-z}' \
  'r:|[._-]=* r:|=*'

zstyle ':completion:*' list-colors \
  'di=34:ln=36:ex=32:pi=33:so=35:bd=33;01:cd=33;01'

export LS_COLORS="${LS_COLORS}:di=1;34:ln=1;36:so=1;35:pi=40;33:ex=1;32:bd=40;33;01:cd=40;33;01:su=37;41:sg=30;43:tw=30;42:ow=34;42:"

