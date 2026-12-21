function fsb --description 'Interactive git switch via fzf'
    set -l selected (git branch --all |
        grep -v HEAD |
        sed 's/^[* ]*//' |
        sed 's/^  //' |
        fzf --reverse \
            --preview "git log --color=always --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit {}" \
            --bind "ctrl-d:preview-down,ctrl-u:preview-up")

    test -z "$selected"; and return

    # Remote branch?
    if echo "$selected" | grep -q '^remotes/origin/'
        set -l branch_name (echo "$selected" | sed 's#^remotes/origin/##')
        if git show-ref --verify --quiet "refs/heads/$branch_name"
            git switch "$branch_name"
        else
            git switch -c "$branch_name" --track "origin/$branch_name"
        end
    else
        git switch "$selected"
    end
end
