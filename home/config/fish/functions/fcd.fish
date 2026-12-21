function fcd --description 'cd into a directory selected by fzf'
    set -l base $argv[1]
    test -z "$base"; and set base .
    set -l dir (find $base -path '*/\.*' -prune -o -type d -print 2>/dev/null | fzf +m)
    test -n "$dir"; and cd "$dir"
end
