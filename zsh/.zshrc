export PATH=/usr/local/bin:$PATH

# --- oh-my-zsh ---
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="robbyrussell"
plugins=(git docker docker-compose)
source $ZSH/oh-my-zsh.sh

# Load nvm after oh-my-zsh
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

export DOCKER_HOST="unix://$HOME/.docker/run/docker.sock"

# --- PATH and language runtimes ---
# Order matters: later prepends win.
export PATH=$PATH:$(go env GOPATH)/bin
export PATH="$HOME/.cargo/bin:$PATH"
export PATH="$HOME/.yarn/bin:$PATH"
# for pip3
export PATH="$HOME/Library/Python/3.9/bin:$PATH"
eval "$(rbenv init -)"

# --- Completion ---
# Runs compinit again so ~/.zsh/completion (added after oh-my-zsh's compinit) is picked up.
fpath=(~/.zsh/completion $fpath)
complete -C '/usr/local/bin/aws_completer' aws
autoload -Uz compinit && compinit -i

# for rbenv
export LDFLAGS="-L/opt/homebrew/opt/capstone/lib"
export CPPFLAGS="-I/opt/homebrew/opt/capstone/include"

# --- History ---
setopt histignorespace           # skip cmds w/ leading space from history
export HSTR_CONFIG=hicolor
export HSTR_TIOCSTI=y

eval "$(gh completion -s zsh)"

export GOPATH=$HOME/go
# fzf key bindings and fuzzy completion (also takes Ctrl-R)
eval "$(fzf --zsh)"

export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init -)"

# GNU coreutils (gdate etc.) over the BSD ones
PATH="/opt/homebrew/opt/coreutils/libexec/gnubin:$PATH"

# CTRL-/ to toggle small preview window to see the full command
# CTRL-Y to copy the command into clipboard using pbcopy
export FZF_CTRL_R_OPTS="
  --preview 'echo {}' --preview-window up:3:hidden:wrap
  --bind 'ctrl-/:toggle-preview'
  --bind 'ctrl-y:execute-silent(echo -n {2..} | pbcopy)+abort'
  --color header:italic
  --header 'Press CTRL-Y to copy command into clipboard'"
# Preview file content using bat
export FZF_CTRL_T_OPTS="
  --walker-skip .git,node_modules,target
  --preview 'bat -n --color=always {}'
  --bind 'ctrl-/:change-preview-window(down|hidden|)'"

### MANAGED BY RANCHER DESKTOP START (DO NOT EDIT)
export PATH="/Users/asaryu/.rd/bin:$PATH"
### MANAGED BY RANCHER DESKTOP END (DO NOT EDIT)

source $HOME/.config/broot/launcher/bash/br

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

export PATH="/opt/homebrew/opt/libpq/bin:$PATH"
export GH_PACKAGES_TOKEN=$(gh auth token)

# Added by Antigravity CLI installer
export PATH="$HOME/.local/bin:$PATH"
# Added by Kiro CLI
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="${PATH:+$PATH:}$HOME/.local/bin" ;; esac

eval "$(zoxide init zsh)"

# --- Aliases ---
alias vim=nvim
alias vimconf='nvim ~/.config/nvim/init.lua'
alias lg=lazygit
alias lzd='lazydocker'
alias csview='ov -H1 -C -d',' -c --column-rainbow --wrap=false '
alias hh="history | fzf"
alias k=kubectl
alias tmuxa="tmux attach -t 0"

# Secrets and machine-local settings (not in this repo)
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local
