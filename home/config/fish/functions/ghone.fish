function ghone --description 'Clone a github repo (user/repo) via ssh'
    git clone "git@github.com:$argv[1]" $argv[2..-1]
end
