function fo --description 'Fuzzy-open a file: ctrl-o → `open`, enter/ctrl-e → $EDITOR'
    set -l out (fzf --preview "bat {} --color always" --query="$argv[1]" --exit-0 --expect=ctrl-o,ctrl-e)
    set -l key $out[1]
    set -l file $out[2]
    set -l editor $EDITOR
    test -z "$editor"; and set editor vim
    if test -n "$file"
        if test "$key" = ctrl-o
            open "$file"
        else
            $editor "$file"
        end
    end
end
