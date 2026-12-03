# 20-runtimes.zsh: language runtimes. node and bun come from mise (config/mise/config.toml),
# whose activation below puts them first on PATH; mise also switches versions per folder, so
# nvm isn't needed. Homebrew's own node, bun and nvm were removed in Task 25.

# mise: per-folder tool versions and settings (a repo's mise.toml). After the other PATH setup,
# so the tools a project pins come first while you're inside it.
command -v mise >/dev/null && eval "$(mise activate zsh)"
