function fbrun --description 'Uninstall brew packages selected via fzf'
    set -l uninst (brew leaves | fzf -m)
    if test -n "$uninst"
        for prog in $uninst
            brew uninstall $prog
        end
    end
end
