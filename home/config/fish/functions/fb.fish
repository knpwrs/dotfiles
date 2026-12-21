function fb --description 'Fuzzy-open files with bat'
    set -l files (fzf --query="$argv[1]" --multi --select-1 --exit-0)
    test -n "$files"; and bat $files --paging auto
end
