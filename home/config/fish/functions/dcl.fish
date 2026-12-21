function dcl --description 'docker compose logs -f for a named service'
    docker logs -f (docker compose ps -q $argv[1])
end
