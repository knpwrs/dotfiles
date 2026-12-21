function fkill --description 'Fuzzy-pick a process and kill it (default signal 9)'
    set -l sig $argv[1]
    test -z "$sig"; and set sig 9
    set -l pid (ps -ef | sed 1d | fzf -m | awk '{print $2}')
    if test -n "$pid"
        echo $pid | xargs kill -$sig
    end
end
