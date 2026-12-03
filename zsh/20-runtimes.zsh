# 20-runtimes.zsh: language runtimes and version managers. node and bun now come from mise
# (config/mise/config.toml), whose activation at the bottom puts them first on PATH. nvm and the
# bun lines stay until Task 25 decides on removing Homebrew's node and bun.

# nvm, the Node version manager, installed by Homebrew.
export NVM_DIR="$HOME/.nvm"                                                              # where nvm keeps Node versions
[ -s "$(brew --prefix)/opt/nvm/nvm.sh" ] && \. "$(brew --prefix)/opt/nvm/nvm.sh"         # loads nvm itself
[ -s "$(brew --prefix)/opt/nvm/etc/bash_completion.d/nvm" ] && \. "$(brew --prefix)/opt/nvm/etc/bash_completion.d/nvm" # tab completion for nvm

# bun, the JavaScript runtime.
export BUN_INSTALL="$HOME/.bun"          # where bun is installed
export PATH="$BUN_INSTALL/bin:$PATH"     # puts bun on PATH

# mise: per-folder tool versions and settings (a repo's mise.toml). After the other PATH setup,
# so the tools a project pins come first while you're inside it.
command -v mise >/dev/null && eval "$(mise activate zsh)"
