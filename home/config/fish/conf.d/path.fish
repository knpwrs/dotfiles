# PATH setup (mirrors zprofile)

# Discover Homebrew prefix
set -l brew_prefix
if type -q brew
    set brew_prefix (brew --prefix)
else if test -x /opt/homebrew/bin/brew
    set brew_prefix (/opt/homebrew/bin/brew --prefix)
end

# Build list of paths to prepend, in priority order (highest first).
# fish_add_path -gp prepends each arg; when called with multiple, it
# places them in front of PATH preserving their given order.
set -l new_paths \
    $HOME/.bun/bin \
    $HOME/.cargo/bin \
    $HOME/bin \
    $HOME/.bin \
    $HOME/.local/bin \
    $WHALEBREW_INSTALL_PATH

if test -n "$brew_prefix"
    set -a new_paths \
        $brew_prefix/opt/coreutils/libexec/gnubin \
        $brew_prefix/opt/gnu-sed/libexec/gnubin \
        $brew_prefix/opt/gnu-tar/libexec/gnubin \
        $brew_prefix/opt/gnu-which/libexec/gnubin \
        $brew_prefix/opt/make/libexec/gnubin \
        $brew_prefix/bin
end

# Filter to existing directories only, then prepend (reverse-iterate so
# the first entry in $new_paths ends up at the front of PATH)
for p in $new_paths[-1..1]
    if test -d $p
        fish_add_path -gp $p
    end
end

# MANPATH: put GNU coreutils man pages first when brew is present
if test -n "$brew_prefix"
    if set -q MANPATH
        set -gx MANPATH $brew_prefix/opt/coreutils/libexec/gnuman $brew_prefix/share/man $MANPATH
    else
        set -gx MANPATH $brew_prefix/opt/coreutils/libexec/gnuman $brew_prefix/share/man ""
    end
end
