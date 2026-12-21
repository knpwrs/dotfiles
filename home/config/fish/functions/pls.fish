function pls --description 'Re-run the previous command with sudo'
    eval sudo $history[1]
end
