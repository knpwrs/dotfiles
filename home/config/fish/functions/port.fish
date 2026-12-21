function port --description 'Show what is listening on the given port'
    lsof -n -i:$argv[1] | grep LISTEN
end
