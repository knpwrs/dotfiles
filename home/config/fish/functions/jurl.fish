function jurl --description 'JIRA ticket URL for the current branch'
    set -l ticket (current_branch | cut -d ' ' -f 2 | cut -d / -f 1)
    echo "https://$JIRA_TEAM.atlassian.net/browse/$ticket"
end
