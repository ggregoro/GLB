# ------------------------------------------------------------
# History (zsh has no useful defaults on its own -- Oh My Zsh used
# to set these; nothing replaced them when it was removed)
# ------------------------------------------------------------
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt APPEND_HISTORY
setopt EXTENDED_HISTORY
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_VERIFY
setopt INC_APPEND_HISTORY
setopt SHARE_HISTORY

# ------------------------------------------------------------
# User binaries (glb itself lives here - see lib/completions.sh)
# ------------------------------------------------------------
export PATH="$HOME/.local/bin:$PATH"

# ------------------------------------------------------------
# snap binaries (e.g. yazi, installed via GLB's snap extras method).
# Appended, not prepended: ~/.local/bin must stay ahead of /snap/bin so
# a GLB-installed upstream binary beats a same-named snap.
# ------------------------------------------------------------
if [ -d /snap/bin ]; then
    export PATH="$PATH:/snap/bin"
fi

# ------------------------------------------------------------
# Completions (zsh has no completion system on its own -- Oh My Zsh
# used to init this too; glb's own completion lives in the fpath dir
# below, see lib/completions.sh)
# ------------------------------------------------------------
fpath=("$HOME/.local/share/zsh/completions" $fpath)
autoload -Uz compinit
compinit

# ------------------------------------------------------------
# eza (modern ls) with plain ls fallback
# ------------------------------------------------------------
if command -v eza >/dev/null 2>&1; then
    alias ls='eza --icons --git --group-directories-first'
    alias ll='eza --icons --git --hyperlink -lah --group-directories-first'
    alias la='eza --icons --git --hyperlink -la --group-directories-first'
    alias l='eza --icons --git --hyperlink -l --group-directories-first'
    alias lt='eza --tree --level=2 --long --icons --git'
    alias lta='lt -a'
else
    alias ll='ls -lah'
    alias la='ls -la'
    alias l='ls -l'
fi

# ------------------------------------------------------------
# bat
# ------------------------------------------------------------
if command -v batcat >/dev/null 2>&1; then
    alias cat='batcat'
elif command -v bat >/dev/null 2>&1; then
    alias cat='bat'
fi

# ------------------------------------------------------------
# Navigation
# ------------------------------------------------------------
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias home='cd ~'

# ------------------------------------------------------------
# Directories
# ------------------------------------------------------------
alias md='mkdir -p'
alias rd='rmdir'

# ------------------------------------------------------------
# System
# ------------------------------------------------------------
alias ff='fastfetch'
alias c='clear'
alias cls='clear'
alias reload='source ~/.zshrc'

# ------------------------------------------------------------
# Git (same short names as the ML4W Hyprland dotfiles)
# ------------------------------------------------------------
alias gs='git status'
alias ga='git add'
alias gc='git commit -m'
alias gp='git push'
alias gpl='git pull'
alias gst='git stash'
alias gsp='git stash; git pull'
alias gfo='git fetch origin'
alias gcheck='git checkout'
alias gcredential='git config credential.helper store'

# ------------------------------------------------------------
# Package manager shortcuts (auto-detected: apt/dnf/pacman/zypper)
# ------------------------------------------------------------
if command -v apt >/dev/null 2>&1; then
    alias update='sudo apt update && sudo apt upgrade'
    alias install='sudo apt install'
    alias remove='sudo apt remove'
    alias search='apt search'
elif command -v dnf >/dev/null 2>&1; then
    alias update='sudo dnf upgrade'
    alias install='sudo dnf install'
    alias remove='sudo dnf remove'
    alias search='dnf search'
elif command -v pacman >/dev/null 2>&1; then
    # `update` brings the whole system current: repo + AUR updates, then
    # Flatpak apps. Uses whichever AUR helper is installed (paru, then
    # yay), else plain `sudo pacman -Syu`. Stops at the first step that
    # fails or is declined. Extra arguments pass through to the package
    # step.
    # First shows the 3 newest Arch news headlines (some updates need a
    # manual step). Needs paru or yay; skipped quietly when offline.
    update() {
        local helper="" news=""
        if command -v paru >/dev/null 2>&1; then
            helper=paru
        elif command -v yay >/dev/null 2>&1; then
            helper=yay
        fi
        if [ -n "$helper" ]; then
            news="$(timeout 10 "$helper" -Pwwq 2>/dev/null | sort | tail -n 3)"
            if [ -n "$news" ]; then
                printf ':: Latest Arch news (https://archlinux.org/news/)\n%s\n\n' "$news"
            fi
        fi
        if command -v paru >/dev/null 2>&1; then
            paru -Syu "$@" || return $?
        elif command -v yay >/dev/null 2>&1; then
            yay -Syu "$@" || return $?
        else
            sudo pacman -Syu "$@" || return $?
        fi
        if command -v flatpak >/dev/null 2>&1; then
            flatpak update
        fi
    }
    alias install='sudo pacman -S'
    alias remove='sudo pacman -Rns'
    alias search='pacman -Ss'
elif command -v zypper >/dev/null 2>&1; then
    alias update='sudo zypper refresh && sudo zypper update'
    alias install='sudo zypper install'
    alias remove='sudo zypper remove'
    alias search='zypper search'
fi

# ------------------------------------------------------------
# Editors
# ------------------------------------------------------------
if command -v fresh-editor >/dev/null 2>&1; then
    export EDITOR=fresh-editor VISUAL=fresh-editor
    alias editzsh='fresh-editor ~/.zshrc'
    alias editstarship='fresh-editor ~/.config/starship.toml'
elif command -v fresh >/dev/null 2>&1; then
    export EDITOR=fresh VISUAL=fresh
    alias editzsh='fresh ~/.zshrc'
    alias editstarship='fresh ~/.config/starship.toml'
fi

# ------------------------------------------------------------
# zoxide
# ------------------------------------------------------------
if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init zsh)"
fi

# ------------------------------------------------------------
# fzf
# ------------------------------------------------------------
if [ -f /usr/share/doc/fzf/examples/key-bindings.zsh ]; then
    source /usr/share/doc/fzf/examples/key-bindings.zsh
elif [ -f /usr/share/fzf/key-bindings.zsh ]; then
    source /usr/share/fzf/key-bindings.zsh
fi

# Force fzf to open as a pop-up taking up 40% of the screen height from the bottom
export FZF_DEFAULT_OPTS="--height 40% --layout=reverse --border"
export FZF_TMUX_OPTS="-p 80%,40%"

# ------------------------------------------------------------
# atuin (searchable, synced shell history - replaces Ctrl-R).
# Sourced after fzf so atuin's Ctrl-R binding wins. --disable-up-arrow
# keeps plain Up as normal per-session history.
# ------------------------------------------------------------
if command -v atuin >/dev/null 2>&1; then
    eval "$(atuin init zsh --disable-up-arrow)"
fi

# ------------------------------------------------------------
# Homebrew
# ------------------------------------------------------------
if [ -x /home/linuxbrew/.linuxbrew/bin/brew ]; then
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi

# ------------------------------------------------------------
# Rust / Cargo (cargo install puts binaries in ~/.cargo/bin)
# ------------------------------------------------------------
if [ -d "$HOME/.cargo/bin" ]; then
    export PATH="$HOME/.cargo/bin:$PATH"
fi

# ------------------------------------------------------------
# Framework-free plugins vendored by `glb restore` (see lib/plugins.sh)
# ------------------------------------------------------------
source "$HOME/.local/share/glb/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh"

# ------------------------------------------------------------
# Starship Prompt (one-line pills, purple clock — see
# ~/.config/starship.toml / lib/prompt.sh / `glb prompt`).
# STARSHIP_CONFIG is set explicitly, not left to default, so a value
# leaked from another shell's environment can never override it.
# ------------------------------------------------------------
export STARSHIP_CONFIG="$HOME/.config/starship.toml"
eval "$(starship init zsh)"

# Must be sourced last
source "$HOME/.local/share/glb/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
