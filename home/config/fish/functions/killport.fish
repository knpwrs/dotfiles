function killport --description 'Kill whatever is listening on the given port'
    set -l pid (port $argv[1] | awk '{print $2}')
    if test -n "$pid"
        printf '%s\n' $pid | sort -u | xargs -n1 kill -9
    else
        echo "No process found on port $argv[1]"
    end
end
