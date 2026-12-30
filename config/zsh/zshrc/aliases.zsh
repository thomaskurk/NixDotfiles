alias nrs='sudo nixos-rebuild switch --flake ~/NixDotfiles#nixos'
alias cnd='cd ~/NixDotfiles'

alias ls='eza -la --group-directories-first --icons=always'
alias l='eza -la --group-directories-first --icons=always'
alias ll='eza -ll --group-directories-first --icons=always'
alias lo='ll --group-directories-first --sort=modified'
alias adb='HOME="$XDG_DATA_HOME"/android adb'

alias ..="cd .."
alias ...='../..'
alias grep='grep --color=auto'

# mpd
alias mpd-start='mpd ~/.config/mpd/mpd.conf'
alias mpd-stop='killall -9 mpd'
alias mpd-restart='killall -9 mpd; mpd ~/.config/mpd/mpd.conf'

