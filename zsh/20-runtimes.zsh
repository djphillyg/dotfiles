# 20-runtimes.zsh: language runtimes and version managers. node and bun come from mise
# (config/mise/config.toml), whose activation at the bottom puts them first on PATH. mise also
# switches node per folder, so nvm isn't loaded. The bun lines stay until Task 25 decides on
# removing Homebrew's node and bun.

# bun, the JavaScript runtime.
export BUN_INSTALL="$HOME/.bun"          # where bun is installed
export PATH="$BUN_INSTALL/bin:$PATH"     # puts bun on PATH

# mise: per-folder tool versions and settings (a repo's mise.toml). After the other PATH setup,
# so the tools a project pins come first while you're inside it.
command -v mise >/dev/null && eval "$(mise activate zsh)"
