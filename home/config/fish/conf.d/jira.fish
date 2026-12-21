# Jira abbreviations (mirrors lib/jira.zsh). Function bodies live in functions/.
abbr --add fj 'fjql "order%20by%20updated%20DESC"'
abbr --add fjm 'fjql "assignee%20%3D%20currentUser()%20AND%20resolution%20%3D%20Unresolved%20order%20by%20updated%20DESC"'
abbr --add jopen 'open (jurl)'
abbr --add jcp 'jurl | pbcopy'
