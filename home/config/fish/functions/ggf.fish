function ggf --description 'git push --force-with-lease origin <branch|current>'
    set -l b $argv[1]
    test -z "$b"; and set b (current_branch)
    git push --force-with-lease origin $b
end
