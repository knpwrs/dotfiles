function jql --description 'Query JIRA via REST and print key: summary lines'
    set -l page $argv[2]
    test -z "$page"; and set page 0
    curl "https://$JIRA_TEAM.atlassian.net/rest/api/2/search?jql=$argv[1]&maxResults=100&startAt="(math $page \* 100) \
        -s -u "$JIRA_USER:$JIRA_TOKEN" \
        | jq -r '.issues[] | "\(.key): \(.fields.summary)"'
end
