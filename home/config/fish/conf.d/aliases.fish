# General aliases (mirrors lib/aliases.zsh)
#
# Uses `abbr` rather than `alias` so that expansions are visible on the
# command line — fish's equivalent of zsh's globalias. Space/enter expands.

# ls: prefer eza, fall back to gnu ls (--color) or BSD ls (-G)
if type -q eza
    abbr --add ls eza
else if ls --color -d . &>/dev/null
    abbr --add ls 'ls --color=tty'
else
    abbr --add ls 'ls -G'
end

# Parent-dir shortcuts — expand anywhere on the line, not just command pos
abbr --add --position anywhere -- ... ../..
abbr --add --position anywhere -- .... ../../..
abbr --add --position anywhere -- ..... ../../../..
abbr --add --position anywhere -- ...... ../../../../..

# Previous directory
abbr --add c1 'cd -'
# zsh's cd -N walks the dir stack; prevd N walks fish's dir history
abbr --add c2 'prevd 2'
abbr --add c3 'prevd 3'
abbr --add c4 'prevd 4'
abbr --add c5 'prevd 5'
abbr --add c6 'prevd 6'
abbr --add c7 'prevd 7'
abbr --add c8 'prevd 8'
abbr --add c9 'prevd 9'
abbr --add cdd 'cd -'
abbr --add cpr 'cp -r'

# Making/removing dirs
abbr --add md 'mkdir -p'
abbr --add rd rmdir
abbr --add rf 'rm -rf'
abbr --add rr 'rm -r'

# Directory stack
abbr --add d dirh
abbr --add pu pushd
abbr --add po popd

# ls variants
abbr --add l 'ls -lah'
abbr --add la 'ls -lah'
abbr --add ll 'ls -lh'

# macOS Finder
if test (uname) = Darwin
    abbr --add show 'open -R'
end

# Kill helpers
abbr --add KILL 'killall -KILL'
abbr --add resume 'kill -CONT'
abbr --add kz 'kill -9 %1'

abbr --add hb HandBrakeCLI
abbr --add j just
abbr --add tb terminal-browser
abbr --add osvg 'svgo -i - -o - --pretty --multipass --enable=removeXMLNS'
abbr --add rsc 'rsync -avz'
abbr --add update 'sudo softwareupdate -i -a; brew update; brew upgrade --all; brew cleanup'

# Editor
abbr --add v nvim
abbr --add vd vidir
abbr --add vim nvim
abbr --add vims 'nvim -S Session.vim'
abbr --add vv 'nvim .'
abbr --add tim 'nvim +terminal'

abbr --add fed 'fd -tf | xargs sed -i'

abbr --add o open
abbr --add x xargs

# Ripgrep
abbr --add rgi 'rg -i'
abbr --add rl 'readlink -f'

# Replaces zshr — reload fish
abbr --add fishr 'exec fish -l'

# man alias → superman function. superman itself uses `command man` so
# this doesn't recurse when expanded.
abbr --add man superman

# Public IP
abbr --add ip 'dig @resolver4.opendns.com myip.opendns.com +short -4'
abbr --add ip4 'dig @resolver4.opendns.com myip.opendns.com +short -4'
abbr --add ip6 'dig @ns1.google.com TXT o-o.myaddr.l.google.com +short -6'

# Pasteboard jq
abbr --add pbjq 'pbpaste | jq'

# Copy current directory
abbr --add ppwd 'pwd | tr -d "\n" | pbcopy'

# killport shortcut (see killport function)
abbr --add kp killport
