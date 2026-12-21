function fbrew --description 'Install brew packages selected via fzf'
    set -l inst (brew search | fzf -m)
    if test -n "$inst"
        for prog in $inst
            brew install $prog
        end
    end
end
