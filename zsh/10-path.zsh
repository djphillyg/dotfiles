# 10-path.zsh: folders added to PATH, the list of places the shell looks for commands.

export PATH="$HOME/.local/bin:$PATH" # your own scripts, and tools uv and pipx install

# Every Python that uv manages. uv keeps them under one folder; the versions differ per Mac,
# so this adds whatever is there.
for _uvpy in "$HOME/.local/share/uv/python/"*/bin(N); do
  [ -d "$_uvpy" ] && export PATH="$_uvpy:$PATH"
done
unset _uvpy
