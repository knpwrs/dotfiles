function tbpr --description "Open a PR in terminal-browser: the current branch's PR, or the one given by number"
    set -l url (gh pr view $argv --json url --jq .url); or return
    terminal-browser $url
end
