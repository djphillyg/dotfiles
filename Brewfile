# Brewfile: the Homebrew programs and apps this setup uses, on every Mac. Edit it by hand.
# `mise run brew:install` installs it, together with this Mac's own extras in
# ~/.config/local-overrides/Brewfile, which `mise run capture` writes from what's installed.
# `mise run brew:audit` lists what's installed but in neither file, and what isn't installed.
# To share an extra, move its two lines from the local Brewfile into this one.

# --- The terminal
# GPU-based terminal emulator
cask "kitty"
# The JetBrains Mono font with the Nerd Font icons added; kitty uses it
cask "font-jetbrains-mono-nerd-font"
# Terminal multiplexer
brew "tmux"
# Manage complex tmux sessions easily; `wt` starts each branch session's layout with it
brew "tmuxinator"
# Blazing fast terminal file manager written in Rust, based on async I/O; the layout's file pane
brew "yazi"
# Modern and intuitive terminal-based text editor; $EDITOR, and what yazi opens files in
brew "micro"
# Command-line fuzzy finder: Ctrl-R, Ctrl-T and Alt-C in the shell, and wt's pickers
brew "fzf"
# Jump to the folders you use most: `z dot` goes to ~/repos/dotfiles
brew "zoxide"
# Render markdown on the command line; tmux's prefix ? shows KEYS.md with it
brew "glow"
# Display directories as trees (with optional color/HTML output)
brew "tree"

# --- Version control
# Git-compatible distributed version control system
brew "jj"
# Git itself, newer than Apple's; /opt/homebrew/bin comes before /usr/bin on PATH
brew "git"
# Syntax-highlighting pager for git and diff output: side-by-side diffs for git and jj
brew "git-delta"
# GitHub command-line tool
brew "gh"

# --- Tools the tasks use
# Polyglot runtime manager (asdf rust clone); runs every task, and installs node and bun
brew "mise"
# Tool for working with usage-spec CLIs; mise uses it for tab completion of tasks and their flags
brew "usage"
# Lightweight and flexible command-line JSON processor; the Claude settings tasks use it
brew "jq"
# Command-line pager for JSON data
brew "jless"
# Internet file retriever
brew "wget"

# --- Containers
# Pack, ship and run any application as a lightweight container: the `docker` command
brew "docker"
# Isolated development environments using Docker
brew "docker-compose"
# Container runtimes on MacOS (and Linux) with minimal setup: runs docker without Docker Desktop
brew "colima"

# --- The editor
# Open-source code editor
cask "visual-studio-code"
