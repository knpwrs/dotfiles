function superman --description 'man, with --help via bat as a fallback'
    # `command man` bypasses the `man → superman` abbr/function
    command man $argv[1]; or $argv[1] --help 2>&1 | bat -plhelp
end
