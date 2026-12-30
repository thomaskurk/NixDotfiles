export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_CACHE_HOME="$HOME/.cache"

. "/etc/profiles/per-user/thom17/etc/profile.d/hm-session-vars.sh"
export HISTFILE="${XDG_STATE_HOME}"/bash/history
export GTK2_RC_FILES="$XDG_CONFIG_HOME"/gtk-2.0/gtkrc

export PATH="$HOME/.local/bin:$PATH"
export SPICETIFY_INSTALL="$HOME/.local/share/spicetify"
export ANDROID_USER_HOME="$XDG_DATA_HOME"/android
export MANPAGER="nvim +Man!"
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow'
export EDITOR="nvim"

# ── environment variables ─────────────────────────────────────
export WINEPREFIX="$XDG_DATA_HOME/wine"
export CARGO_HOME="$XDG_DATA_HOME/cargo"
export GNUPGHOME="$XDG_DATA_HOME/gnupg"
export NPM_CONFIG_USERCONFIG="$XDG_CONFIG_HOME/npm/npmrc"
export NVM_DIR="$XDG_CONFIG_HOME/nvm"
export GOPATH="$XDG_DATA_HOME/go"
export GOMODCACHE="$XDG_CACHE_HOME/go/mod"
export LESSHISTFILE="$XDG_STATE_HOME/less/history"
export NSS_DB_HOME="$XDG_DATA_HOME/pki"
export TERMINAL=kitty
export COLORTERM=truecolor

# ── history ───────────────────────────────────────────────────
HISTFILE="$XDG_STATE_HOME/bash/history"
HISTSIZE=10000
HISTFILESIZE=20000
HISTCONTROL=ignoreboth
shopt -s histappend cmdhist


alias nrs='sudo nixos-rebuild switch --flake ~/NixDotfiles#nixos'
alias nxd='cd ~/NixDotfiles'

alias ls='eza -la --group-directories-first --icons=always'
alias l='eza -la --group-directories-first --icons=always'
alias ll='eza -ll --group-directories-first --icons=always'
alias lo='ll --group-directories-first --sort=modified'
#alias fastfetch='fastfetch -c theme'
alias adb='HOME="$XDG_DATA_HOME"/android adb'
#alias ff='fastfetch -c ~/.config/fastfetch/themes/16'
alias tm='tmux'
alias v='nvim'
alias c='z'

# nixos stuff
#alias nrs='sudo nixos-rebuild switch --flake ~/nixos-dotfiles?submodules=1#nixos-btw'
#alias nc='nvim ~/nixos-dotfiles/.'

# stuff that wont really change
alias ..="cd .."
alias ...='../..'
alias grep='grep --color=auto'

# Source private aliases (SSH hosts, secrets, etc)
#if [ -f ~/.bashrc.local ]; then
#    source ~/.bashrc.local
#fi


eval "$(direnv hook bash)"
eval "$(zoxide init bash)"
[ -r "$HOME/.config/bash/ryoku.bash" ] && . "$HOME/.config/bash/ryoku.bash"
