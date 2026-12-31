zmodload zsh/terminfo

bindkey "$terminfo[kcub1]" backward-char
bindkey "$terminfo[kcuf1]" forward-char
bindkey "$terminfo[kcuu1]" up-line-or-history
bindkey "$terminfo[kcud1]" down-line-or-history

bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word

bindkey '^[f' forward-word
bindkey '^[b' backward-word

bindkey "$terminfo[khome]" beginning-of-line
bindkey "$terminfo[kend]" end-of-line

bindkey "$terminfo[kdch1]" delete-char
bindkey '^?' backward-delete-char
bindkey '^[[3;5~' kill-word

autoload -U up-line-or-beginning-search
autoload -U down-line-or-beginning-search

zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search

bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down

bindkey '^Z' undo
#bindkey '^R' history-incremental-search-backward
