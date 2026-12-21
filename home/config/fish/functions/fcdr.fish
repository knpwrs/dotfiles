function fcdr --description 'cd into an ancestor directory selected by fzf'
    set -l start $argv[1]
    test -z "$start"; and set start $PWD
    set -l start (realpath $start)
    set -l dirs
    set -l cur $start
    while test -d "$cur"
        set -a dirs $cur
        if test "$cur" = /
            break
        end
        set cur (dirname $cur)
    end
    set -l selected (printf '%s\n' $dirs | fzf --tac)
    test -n "$selected"; and cd "$selected"
end
