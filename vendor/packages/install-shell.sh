#!/usr/bin/env zsh

# Register brew-installed shells and make fish the login shell (skipped in CI)
[ -z ${CI+x} ] || exit 0

for shell in $(brew --prefix)/bin/{zsh,fish}; do
  [ -x $shell ] || continue
  if ! grep -qxF $shell /etc/shells; then
    echo $shell | sudo tee -a /etc/shells
  fi
done

fish=$(brew --prefix)/bin/fish
if [ -x $fish ] && [ "$(dscl . -read ~ UserShell | awk '{print $2}')" != "$fish" ]; then
  chsh -s $fish
fi
