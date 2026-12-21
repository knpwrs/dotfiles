function yo --description 'jo → yaml via yq'
    jo $argv | yq -P
end
