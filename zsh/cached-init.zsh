# cached-init.zsh: `cached_init`, for the setup scripts some programs print (brew shellenv,
# fzf --zsh, zoxide init). Running the program in every new shell costs a program start each
# time, and on a busy Mac one start can stall for a quarter of a second or more. So the script
# is saved once in ~/.cache/zsh/ and read from there, which starts no program at all. It's made
# again when the program changes: an upgrade gives it a newer file than the saved script.
#
# Only for scripts that print the same thing in any folder and environment. Not mise's: its
# script holds this shell's PATH at the moment it ran, so mise activates as before.
# Loaded by zprofile (for brew) and zshrc (for the rest); no number in the name, so zshrc's loop
# over zsh/[0-9]*.zsh doesn't load it again.

(( $+functions[cached_init] )) && return 0  # loaded already (zprofile, then zshrc)

# cached_init <name> <program> [args…]: source what `<program> args…` prints, through the saved
# copy ~/.cache/zsh/<name>.zsh. Returns 1, loading nothing, if the program isn't installed.
cached_init() {
  local name=$1 prog=${commands[$2]:-$2}     # the program's full path ($commands is zsh's PATH lookup)
  shift 2                                    # what's left is the program's arguments
  [[ -x $prog ]] || return 1                 # not installed: nothing to load
  local file=${XDG_CACHE_HOME:-$HOME/.cache}/zsh/$name.zsh
  if [[ ! -s $file || ${prog:A} -nt $file ]]; then  # no saved copy, or the program is newer (:A follows Homebrew's link to the real file)
    [[ -d ${file:h} ]] || mkdir -p ${file:h}        # make ~/.cache/zsh the first time
    if "$prog" "$@" >| $file.$$ 2>/dev/null; then   # write to a temporary name first, so a failed run leaves no half file
      mv -f $file.$$ $file                          # then put it in place
    else
      rm -f $file.$$; return 1                      # the program failed: load nothing
    fi
  fi
  source $file                               # the saved script
}
