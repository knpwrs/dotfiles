function rlw --description 'Resolve the real path of a command'
    set -l cmd (command -s $argv[1]); or return
    readlink -f $cmd
end
