#!/usr/bin/env zsh

if  [[ "$OSTYPE" = darwin* ]]; then
  sudo xcodebuild -license accept
  hash brew 2>/dev/null || { /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" }
  brew update
  brew upgrade
  brew bundle
  brew cleanup
  # Use brew-installed fish as the login shell
  $DOTPACKAGES/install-shell.sh
  # Setup fzf
  yes | $(brew --prefix)/opt/fzf/install
  # Set default applications
  duti -s com.qvacua.VimR .txt all
  duti -s org.videolan.vlc .mp4 all
else
  echo "Not on macOS. Skipping mac packages."
fi
