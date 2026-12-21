function mdf --description 'Open a man page as a PDF in Preview'
    man -t $argv[1] | open -f -a Preview
end
