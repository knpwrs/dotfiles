function fdf --description 'cd into the directory of a file selected by fzf'
    set -l file (fzf +m -q "$argv[1]")
    test -n "$file"; and cd (dirname "$file")
end
