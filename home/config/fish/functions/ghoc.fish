function ghoc --description 'Count lines of code in a github repo via gloc'
    gloc "https://github.com/$argv[1]"
end
