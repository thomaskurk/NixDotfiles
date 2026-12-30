# ── environment variables ─────────────────────────────────────
export WINEPREFIX="$XDG_DATA_HOME/wine"
export CARGO_HOME="$XDG_DATA_HOME/cargo"
export GNUPGHOME="$XDG_DATA_HOME/gnupg"
export NVM_DIR="$XDG_CONFIG_HOME/nvm"
export GOPATH="$XDG_DATA_HOME/go"
export GOMODCACHE="$XDG_CACHE_HOME/go/mod"
export LESSHISTFILE="$XDG_STATE_HOME/less/history"
export NSS_DB_HOME="$XDG_DATA_HOME/pki"
export TERMINAL=kitty
export COLORTERM=truecolor
export VIRTUAL_ENV_DISABLE_PROMPT=1
export CONDA_CHANGEPS1=false

# Cargo
export CARGO_HOME="$XDG_DATA_HOME/cargo"

# Dotnet
export DOTNET_CLI_HOME="$XDG_DATA_HOME/dotnet"

# GnuPG
export GNUPGHOME="$XDG_DATA_HOME/gnupg"

# Nimble
export NIMBLE_DIR="$XDG_DATA_HOME/nimble"

# Wine
export WINEPREFIX="$XDG_DATA_HOME/wine"

# Node
export NPM_CONFIG_USERCONFIG="$XDG_CONFIG_HOME/npm/npmrc"
export NPM_CONFIG_CACHE="$XDG_CACHE_HOME/npm"
export NPM_CONFIG_TMP="${XDG_RUNTIME_DIR:-/tmp}/npm"
export NPM_CONFIG_INIT_MODULE="$XDG_CONFIG_HOME/npm/config/npm-init.js"
export NVM_DIR="$XDG_CONFIG_HOME/nvm"

# Python
export PYTHON_HISTORY="$XDG_STATE_HOME/python/history"

# Pki
export NSS_DB_HOME="$XDG_DATA_HOME/pki"

# NuGet
export NUGET_PACKAGES="$XDG_DATA_HOME/NuGetPackages"
export NUGET_HTTP_CACHE_PATH="$XDG_CACHE_HOME/NuGet"

# Icons
export XCURSOR_PATH="$XDG_DATA_HOME/icons:/run/current-system/sw/share/icons"
export XCURSOR_PATH=/run/current-system/sw/share/icons:$XDG_DATA_HOME/icons

# Spicetify
export SPICETIFY_INSTALL="$HOME/.local/share/spicetify"

# Android
export ANDROID_USER_HOME="$XDG_DATA_HOME"/android

# Man page
export MANPAGER="nvim +Man!"

# Fzf
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow'

# Waka
export WAKATIME_HOME="$XDG_CONFIG_HOME/wakatime"

# Go
export GOPATH="$XDG_DATA_HOME/go"
export GOMODCACHE="$XDG_CACHE_HOME/go/mod"

# Zsh
export LESSHISTFILE="$XDG_STATE_HOME/less/history"
export PATH="$HOME/.local/bin:$XDG_DATA_HOME/cargo/bin:$XDG_DATA_HOME/pnpm/bin:$XDG_DATA_HOME/gem/ruby/3.4.0/bin:$PATH"

# Gtk-2
export GTK2_RC_FILES="$XDG_CONFIG_HOME/gtk-2.0/gtkrc"

# Java
export _JAVA_OPTIONS=-Djava.util.prefs.userRoot="$XDG_CONFIG_HOME"/java

# Vim
export EDITOR=nvim

# Terminal
export TERMINAL=kitty
export COLORTERM=truecolor

# Renpy
export RENPY_PATH_TO_SAVES="$XDG_DATA_HOME"
