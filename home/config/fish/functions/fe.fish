function fe --description 'Fuzzy-open files in $EDITOR (bypass fzf if single match)'
    set -l files (fzf --preview "bat {} --color always" --query="$argv[1]" --multi --select-1 --exit-0)
    set -l editor $EDITOR
    test -z "$editor"; and set editor vim
    test -n "$files"; and $editor $files
end
