function fnp --description 'Fuzzy-find an installed npm package and preview its package.json'
    jq -r '[.dependencies | to_entries[] | .key][], [.devDependencies | to_entries[] | .key][]' < package.json \
        | sort \
        | fzf --preview='jq . node_modules/{}/package.json' \
              --bind='ctrl-h:execute(open $(jq -r .homepage node_modules/{}/package.json))'
end
