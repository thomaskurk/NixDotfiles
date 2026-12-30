source ~/.config/zsh/zshrc/aliases.zsh
source ~/.config/zsh/zshrc/history.zsh
source ~/.config/zsh/zshrc/plugins.zsh
source ~/.config/zsh/zshrc/completion.zsh
source ~/.config/zsh/zshrc/binds.zsh
source ~/.config/zsh/zshrc/lazyload.zsh
source ~/.config/zsh/zshrc/prompt.zsh

command -v direnv >/dev/null && eval "$(direnv hook zsh)"

bindkey -r '^L'
clear-scrollback() {
    printf '\033[2J\033[3J\033[H'
    zle .reset-prompt
    zle -R
}

zle -N clear-scrollback
KEYTIMEOUT=1
bindkey '^L' clear-scrollback
