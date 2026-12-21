function explain --description 'Open explainshell for the previous command'
    set -l cmd $history[1]
    set -l encoded (printf '%s' $cmd | node -e 'process.stdout.write(encodeURIComponent(require("fs").readFileSync(0, "utf-8")))')
    open "https://explainshell.com/explain?cmd=$encoded"
end
