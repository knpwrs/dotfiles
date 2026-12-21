function ggp --description 'git push -u origin <branch|current>'
    set -l n (count $argv)
    if test $n -ne 0; and test $n -ne 1
        git push -u origin $argv
    else
        set -l b $argv[1]
        test -z "$b"; and set b (current_branch)
        git push -u origin $b
    end
end
