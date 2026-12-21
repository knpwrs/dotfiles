function ghcd --description 'Clone a github repo (user/repo) and cd into it'
    glcd "git@github.com:$argv[1]" $argv[2]
end
