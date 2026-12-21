# Environment variables (mirrors zshenv / zprofile)

# DOTFILES locations
set -gx DOTFILES $HOME/.dotfiles
set -gx DOTHOME $DOTFILES/home
set -gx DOTLIB $DOTFILES/lib
set -gx DOTPACKAGES $DOTFILES/vendor/packages
set -gx WORKSPACE $HOME/Workspace
set -gx GITHUB $WORKSPACE/github.com
set -gx KNPWRS $GITHUB/knpwrs

# Tool locations
set -gx EGET_BIN $HOME/bin
set -gx NAVI_PATH $HOME/.config/navi
set -gx WHALEBREW_INSTALL_PATH $HOME/.whalebin

# Library path
if set -q LIBRARY_PATH
    set -gx LIBRARY_PATH $LIBRARY_PATH /usr/local/lib
else
    set -gx LIBRARY_PATH /usr/local/lib
end

# macOS: open files in GUI
if test (uname) = Darwin
    set -gx BROWSER open
end

# Editor
set -gx EDITOR nvim
set -gx VISUAL nvim

# Pager
if type -q bat
    set -gx PAGER "bat -p"
    set -gx MANPAGER "sh -c 'col -bx | bat -plman'"
else
    set -gx PAGER "less -R"
end

# Language
if not set -q LANG
    set -gx LANG en_US.UTF-8
end

# Temporary files
if not test -d "$TMPDIR"
    set -gx TMPDIR /tmp/$USER
    mkdir -p -m 700 $TMPDIR
end

# fzf
set -gx FZF_DEFAULT_COMMAND 'fd --type f --hidden -E .git'
set -gx FZF_CTRL_T_COMMAND $FZF_DEFAULT_COMMAND
set -gx FZF_CTRL_T_OPTS "--preview 'bat --style=numbers --color=always {}'"

# gcc-11 as CC (matches lib/gcc-11.zsh)
if type -q gcc-11
    set -gx CC gcc-11
end

# Private env for all shells (plain `export NAME=value` lines), then fish-only extras
if test -f $HOME/.env.local.sh
    source $HOME/.env.local.sh
end
if test -f $HOME/.env.local.fish
    source $HOME/.env.local.fish
end

# Nix
if test -e $HOME/.nix-profile/etc/profile.d/nix.fish
    source $HOME/.nix-profile/etc/profile.d/nix.fish
end
