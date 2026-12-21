function npoh --description 'Open the homepage for an npm package'
    open (npm view $argv[1] homepage)
end
