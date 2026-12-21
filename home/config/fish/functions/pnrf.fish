function pnrf --description 'Run `pnpm run fix` or `pnpm run format`, whichever exists'
    if jq -e '.scripts.fix' package.json >/dev/null 2>&1
        pnpm run fix
    else if jq -e '.scripts.format' package.json >/dev/null 2>&1
        pnpm run format
    else
        echo "No 'fix' or 'format' script found in package.json"
        return 1
    end
end
