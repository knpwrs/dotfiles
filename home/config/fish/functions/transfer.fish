function transfer --description 'Upload a file/dir/stdin to transfer.sh and print the URL'
    if test (count $argv) -eq 0
        echo "No arguments specified. Usage:"
        echo "  transfer /tmp/test.md"
        echo "  cat /tmp/test.md | transfer test.md"
        return 1
    end

    set -l tmpfile (mktemp -t transferXXX)
    set -l file $argv[1]

    if isatty stdin
        set -l basefile (basename "$file" | sed -e 's/[^a-zA-Z0-9._-]/-/g')

        if not test -e "$file"
            echo "File $file doesn't exists."
            return 1
        end

        if test -d "$file"
            set -l zipfile (mktemp -t transferXXX.zip)
            cd (dirname "$file"); and zip -r -q - (basename "$file") >> $zipfile
            curl --progress-bar --upload-file "$zipfile" "https://transfer.sh/$basefile.zip" >> $tmpfile
            rm -f $zipfile
        else
            curl --progress-bar --upload-file "$file" "https://transfer.sh/$basefile" >> $tmpfile
        end
    else
        curl --progress-bar --upload-file "-" "https://transfer.sh/$file" >> $tmpfile
    end

    cat $tmpfile
    rm -f $tmpfile
end
