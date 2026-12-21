function npf --description 'Run `npm run fix` or `npm run format`, whichever exists'
    if jq -e '.scripts.fix' package.json >/dev/null 2>&1
        npm run fix
    else if jq -e '.scripts.format' package.json >/dev/null 2>&1
        npm run format
    else
        echo "No 'fix' or 'format' script found in package.json"
        return 1
    end
end
