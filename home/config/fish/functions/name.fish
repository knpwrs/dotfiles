function name --description 'Set terminal window/tab title via OSC 2'
    printf '\e]2;%s\a' $argv[1]
end
