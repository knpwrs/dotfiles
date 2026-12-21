function git_ticket --description 'Extract a JIRA-style ticket number from the current branch name'
    current_branch | grep -ioE '[A-Z]+-[0-9]+' | head -1 | tr '[:lower:]' '[:upper:]'
end
