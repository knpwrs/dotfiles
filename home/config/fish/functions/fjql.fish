function fjql --description 'Fuzzy-pick a JIRA ticket (5 pages) and open it in the browser'
    set -l ticket (begin
        for req in (seq 0 4)
            jql $argv[1] $req &
        end
        wait
    end | fzf --no-hscroll +m | cut -d : -f 1)

    if test -n "$ticket"
        open "https://$JIRA_TEAM.atlassian.net/browse/$ticket"
    end
end
