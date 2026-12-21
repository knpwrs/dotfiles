function fch --description 'Fuzzy-pick a history entry and put it on the command line'
    set -l cmd (history | fzf +s --tac)
    test -n "$cmd"; and commandline -r -- $cmd
end
