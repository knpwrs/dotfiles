function unbuf --description 'Run a command via unbuffer and strip ANSI escapes'
    set -l prog sed
    if type -q gsed
        set prog gsed
    end
    unbuffer $argv | $prog -r "s/"\e"\[([0-9]{1,3}((;[0-9]{1,3})*)?)?[m|K]//g"
end
