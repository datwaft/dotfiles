# Generated automatically by `p10k`, enables the instant prompt
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Do not load the configuration file if `brew` is not installed
if [[ "$OSTYPE" == darwin* ]]; then
  HOMEBREW_BIN=/opt/homebrew/bin/brew
elif [[ "$OSTYPE" == linux* ]]; then
  HOMEBREW_BIN=/home/linuxbrew/.linuxbrew/bin/brew
fi
[[ -n "$HOMEBREW_BIN" && -x "$HOMEBREW_BIN" ]] || return
export HOMEBREW_BUNDLE_NO_LOCK=1
export HOMEBREW_BUNDLE_FILE="$HOME/.Brewfile"
# Let casks with `auto_updates true` update themselves instead of `brew upgrade`
export HOMEBREW_NO_UPGRADE_AUTO_UPDATES_CASKS=1
eval "$("$HOMEBREW_BIN" shellenv)"
# `brew shellenv` emits nothing if Homebrew's `bin` and `sbin` lead `$PATH`.
# Set `$HOMEBREW_PREFIX` from `$HOMEBREW_BIN` if it was not inherited.
export HOMEBREW_PREFIX="${HOMEBREW_PREFIX:-${HOMEBREW_BIN:h:h}}"
export CC="$HOMEBREW_PREFIX/opt/llvm/bin/clang"
export CXX="$HOMEBREW_PREFIX/opt/llvm/bin/clang++"
[[ "$OSTYPE" == darwin* ]] && export DYLD_LIBRARY_PATH="$HOMEBREW_PREFIX/lib:$DYLD_LIBRARY_PATH"
export LDFLAGS="-L$HOMEBREW_PREFIX/lib"
export CPPFLAGS="-I$HOMEBREW_PREFIX/include"
export LIBRARY_PATH="$LIBRARY_PATH:$HOMEBREW_PREFIX/lib"
export SHARP_IGNORE_GLOBAL_LIBVIPS=1
export PERL5LIB="$HOME/perl5/lib/perl5"

# We are using `antidote` as our plugin manager
zstyle ':antidote:bundle' use-friendly-names 'yes'
# Let `zle` process input between deferred plugin initializations.
zstyle ':antidote:bundle:*' defer-options '-t 0.01'
zstyle ':omz:update' mode disabled
source "$HOMEBREW_PREFIX/opt/antidote/share/antidote/antidote.zsh"
antidote load

# Set colorscheme for `$LS_COLORS`
which vivid &> /dev/null && export LS_COLORS="$(vivid generate rose-pine)"

# Support unlimited number of file descriptors
ulimit -n unlimited

# Load `p10k` configuration
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
# Disable history-substring-search highlighting
HISTORY_SUBSTRING_SEARCH_HIGHLIGHT_FOUND="none"
HISTORY_SUBSTRING_SEARCH_HIGHLIGHT_NOT_FOUND="none"
# Highlight abbreviations
if [[ "$OSTYPE" == darwin* ]]; then
  ZSH_HIGHLIGHT_HIGHLIGHTERS+=(regexp)
  ZSH_HIGHLIGHT_REGEXP=('^[[:blank:][:space:]]*('${(j:|:)${(Qk)ABBR_REGULAR_USER_ABBREVIATIONS}}')$' fg=green,bold)
  ZSH_HIGHLIGHT_REGEXP+=('[[:<:]]('${(j:|:)${(Qk)ABBR_GLOBAL_USER_ABBREVIATIONS}}')$' fg=blue,bold)
else
  (( ${#ABBR_REGULAR_USER_ABBREVIATIONS} )) && {
    ZSH_HIGHLIGHT_HIGHLIGHTERS+=(regexp)
    ZSH_HIGHLIGHT_REGEXP+=('^[[:blank:][:space:]]*('${(j:|:)${(Qk)ABBR_REGULAR_USER_ABBREVIATIONS}}')$' fg=green,bold)
    ZSH_HIGHLIGHT_REGEXP+=('\<('${(j:|:)${(Qk)ABBR_GLOBAL_USER_ABBREVIATIONS}}')$' fg=blue,bold)
  }
fi
# Configure FZF to use Catppuccin colors
export FZF_DEFAULT_OPTS="
  --color=bg+:-1,bg:-1,spinner:#f5e0dc,hl:#f38ba8,gutter:-1
  --color=fg:#cdd6f4,header:#f38ba8,info:-1,pointer:#cba6f7
  --color=marker:#f5e0dc,fg+:#cdd6f4,prompt:#cba6f7,hl+:#cba6f7
  --reverse --no-scrollbar --pointer='➤ ' --info=hidden --border=sharp"

# Enable abbreviations cursor expansion
ABBR_SET_EXPANSION_CURSOR=1
# Define an alias for dotfiles management
alias .jj='jj --repository="$HOME"'
# Define an alias for `ls` if `eza` is installed
which eza &> /dev/null && alias ls="eza -I $'Icon\r'"
# Define an alias for `kitten icat`
alias icat="kitten icat"
# Use `fd` for FZF if it is installed
if which fd &> /dev/null; then
  export FZF_DEFAULT_COMMAND='fd --type file --strip-cwd-prefix --follow --hidden --exclude=.git --color=always'
  export FZF_DEFAULT_OPTS="$FZF_DEFAULT_OPTS --ansi"
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
fi
# Use `zoxide` as `cd`
ZOXIDE_CMD_OVERRIDE=cd
# Suggest first from history and then from completion
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
# Rebind widgets during initialization instead of on every `precmd`.
ZSH_AUTOSUGGEST_MANUAL_REBIND=1
# Always use xterm-256color when SSHing into another machine
alias ssh="TERM=xterm-256color ssh"

# Enable completion
zmodload -i zsh/complist
# Make completion menu take less space
setopt LIST_PACKED
# Define completers to use
zstyle ':completion:*' completer _extensions _complete _approximate
# Case-insensitive completion
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
# Use `LS_COLORS` on completion
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}" "ma=1"
# Highlight current completion item
zstyle ':completion:*' menu select

function zvm_config() {
  # Sandwich-like surround keybinds
  ZVM_VI_SURROUND_BINDKEY=s-prefix
}

function clear-screen-scrollback() {
  emulate -L zsh
  if [[ -n "$REX_BLOCK" ]] && (( LINES > 1 )); then
    printf '\n%.0s' {1..$((LINES - 1))} > /dev/tty
  fi
  zle clear-screen
}

function zvm_after_init() {
  # Search history with <Up> and <Down>
  bindkey '^[[A' history-substring-search-up '^[[B' history-substring-search-down
  # Move to start and end of line with <Home> and <End>
  bindkey '^[[1~' beginning-of-line '^[OH' beginning-of-line '^[[H' beginning-of-line
  bindkey '^[[4~' end-of-line '^[OF' end-of-line '^[[F' end-of-line
  # Move between words with <M-Left> and <M-Right>
  bindkey '^[[1;3D' backward-subword '^[b' backward-subword
  bindkey '^[[1;3C' forward-subword '^[f' forward-subword
  # Remove words using <M-Backspace> and <C-w>
  bindkey '^W' backward-kill-subword '^[^?' backward-kill-subword
  # Remove the whole line using <C-u>
  bindkey '^U' backward-kill-line
  # Use <Tab> and <S-Tab> for completion
  bindkey '^I' menu-complete '^[[Z' reverse-menu-complete
  # Restore arrows in completion mode
  bindkey -M menuselect '^[[D' .backward-char '^[[C' .forward-char
  bindkey -M menuselect '^[[A' .history-substring-search-up '^[[B' .history-substring-search-down
  bindkey -M menuselect '^[[1~' .beginning-of-line '^[[H' .beginning-of-line
  bindkey -M menuselect '^[[4~' .end-of-line '^[[F' .end-of-line
  bindkey -M menuselect '^[[1;3D' .backward-word '^[b' .backward-word
  bindkey -M menuselect '^[[1;3C' .forward-word '^[f' .forward-word
  # Completion configuration
  bindkey -M menuselect '^[' undo '^M' .accept-line ' ' accept-search
  # Edit command line with <C-f>
  autoload -z edit-command-line
  zle -N edit-command-line
  bindkey '^F' edit-command-line
  # Clear screen into scrollback with <C-l> in Rex
  zle -N clear-screen-scrollback
  bindkey '^L' clear-screen-scrollback
  bindkey -M vicmd '^L' clear-screen-scrollback
  # Enable fzf keybinds
  which fzf &> /dev/null && source <(fzf --zsh)
  # Add `fzf-git-log-widget` keybind
  source ~/.zsh/fzf-git-log-widget.zsh
  bindkey '^G' fzf-git-log-widget
  # Restore zsh-abbr keybinds
  zle -N abbr-expand-and-accept
  bindkey '^M' abbr-expand-and-accept ' ' abbr-expand-and-insert '^ ' magic-space
  bindkey -M isearch ' ' magic-space '^ ' abbr-expand-and-insert
  # Configure what characters constitute a word
  export WORDCHARS=''
  # Apply the initial cursor shape even when `zsh-defer` suppresses stdout.
  zvm_update_cursor > /dev/tty
}

# Use user `$TERMINFO`
export TERMINFO_DIRS="$TERMINFO_DIRS:$HOME/.local/share/terminfo"
# Add user binaries to `$PATH`
export PATH="$PATH:$HOME/.local/bin"
export PATH="$PATH:$HOME/.bin"
export PATH="$PATH:$HOME/perl5/bin"
# Add some macOS apps to `$PATH`
if [[ "$OSTYPE" == darwin* ]]; then
  export PATH="$PATH:/Applications/Wezterm.app/Contents/MacOS"
  export PATH="$PATH:/Applications/kitty.app/Contents/MacOS"
  export PATH="$PATH:/Applications/Neovide.app/Contents/MacOS"
fi
# Configure cargo
export PATH="$HOME/.cargo/bin:$PATH"
# Configure Bob (Neovim)
export PATH="$HOME/.local/share/bob/nvim-bin:$PATH"
# Configure GCP SDK
source "$HOMEBREW_PREFIX/share/google-cloud-sdk/path.zsh.inc" 2> /dev/null
source "$HOMEBREW_PREFIX/share/google-cloud-sdk/completion.zsh.inc" 2> /dev/null
# Configure 1Password plugins
[[ -f $HOME/.config/op/plugins.sh ]] && source $HOME/.config/op/plugins.sh
# Use the 1Password SSH agent from Windows
if [[ "$OSTYPE" == linux* && -x "$HOME/.local/bin/start-1password-ssh-agent" ]]; then
  "$HOME/.local/bin/start-1password-ssh-agent" >/dev/null 2>&1
  export SSH_AUTH_SOCK="$HOME/.1password/agent.sock"
fi
# Configure Amp CLI
export PATH="$HOME/.amp/bin:$PATH"
# Configure SDKMAN
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"
# Configure pnpm
if [[ "$OSTYPE" == darwin* ]]; then
  export PNPM_HOME="$HOME/Library/pnpm"
  export PATH="$PNPM_HOME/bin:$PATH"
fi
# Refuse `pip install` outside of a virtual environment
export PIP_REQUIRE_VIRTUALENV=1

# Make `mise` tools available before deferred activation
export PATH="$HOME/.local/share/mise/shims:$PATH"

# Use Neovim as `$EDITOR`
export EDITOR='nvim'
export VISUAL='nvim'
# Use Neovim as `$MANPAGER`
export MANPAGER='nvim +Man!'

# Use UTF-8 locale
export LANG='en_US.UTF-8'
export LC_CTYPE='en_US.UTF-8'

# Add a way to ask codex for commands
source ~/.zsh/ask-terminal-commands.zsh

# Include widgets installed by deferred plugins in `autosuggestions`.
zsh-defer -t 0.01 _zsh_autosuggest_bind_widgets
