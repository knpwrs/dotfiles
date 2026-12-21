function bd --description 'cd to a named parent directory, or up N levels (mirrors zsh-bd)'
    if test (count $argv) -lt 1
        printf 'usage: bd <name-of-any-parent-directory>\n       bd <number-of-folders>\n' >&2
        return 1
    end

    set -l parents (string split -n / -- (path dirname -- $PWD))
    if test "$PWD" != /
        set -p parents /
    end

    # Nearest parent with a matching name wins
    set -l dest .
    for parent in $parents[-1..1]
        set dest $dest/..
        if test "$argv[1]" = "$parent"
            cd $dest
            return
        end
    end

    if string match -qr '^\d+$' -- $argv[1]
        if test $argv[1] -gt (count $parents)
            printf 'bd: Error: Can not go up %s times (not enough parent directories)\n' $argv[1] >&2
            return 1
        end
        cd (string repeat -n $argv[1] ../)
        return
    end

    printf 'bd: Error: No parent directory named "%s"\n' $argv[1] >&2
    return 1
end
