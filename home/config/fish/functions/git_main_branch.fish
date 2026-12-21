function git_main_branch --description 'Detect the main branch for this repo (main/trunk/kyrios/master)'
    command git rev-parse --git-dir &>/dev/null; or return
    for branch in main trunk kyrios
        if command git show-ref -q --verify refs/heads/$branch
            echo $branch
            return
        end
    end
    # No local main branch: use the remote's default branch (origin/HEAD) if known
    set -l remote_head (command git symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null)
    if test -n "$remote_head"
        string replace -r '^origin/' '' -- $remote_head
        return
    end
    echo master
end
