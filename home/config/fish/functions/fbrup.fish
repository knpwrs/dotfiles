function fbrup --description 'Upgrade brew packages selected via fzf'
    set -l upd (brew leaves | fzf -m)
    if test -n "$upd"
        for prog in $upd
            brew upgrade $prog
        end
    end
end
