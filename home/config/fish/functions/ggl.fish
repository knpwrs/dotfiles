function ggl --description 'git pull origin <branch|current> [args...]'
    set -l b
    if test (count $argv) -eq 1
        set b $argv[1]
    else
        set b (current_branch)
    end
    git pull origin $b $argv[2..-1]
end
