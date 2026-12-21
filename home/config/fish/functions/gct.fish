function gct --description 'git commit with ticket-number prefix from branch name'
    set -l ticket (git_ticket)
    if test -n "$ticket"
        git commit -v -e -m "$ticket: " $argv
    else
        echo "No ticket found in branch name"
        return 1
    end
end
