nvm_lazy_load() {
  if [ -s "$NVM_DIR/nvm.sh" ]; then
    source "$NVM_DIR/nvm.sh"
    [ -s "$NVM_DIR/bash_completion" ] && source "$NVM_DIR/bash_completion"
  fi
}

nvm() { unset -f nvm node npm npx; nvm_lazy_load; nvm "$@"; }
node() { unset -f nvm node npm npx; nvm_lazy_load; node "$@"; }
npm() { unset -f nvm node npm npx; nvm_lazy_load; npm "$@"; }
npx() { unset -f nvm node npm npx; nvm_lazy_load; npx "$@"; }
