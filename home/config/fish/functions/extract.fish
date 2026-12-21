function extract --description 'Extract or mount an archive by extension'
    set -l f $argv[1]
    if not test -f "$f"
        echo "'$f' cannot be extracted/mounted via extract()"
        return 1
    end
    switch $f
        case '*.7z'       ; 7z e $f
        case '*.tar.bz2'  ; tar -jxf $f
        case '*.tar.gz'   ; tar -zxf $f
        case '*.bz2'      ; bunzip2 $f
        case '*.dmg'      ; hdiutil mount $f
        case '*.gz'       ; gunzip $f
        case '*.tar'      ; tar -xf $f
        case '*.tbz2'     ; tar -jxf $f
        case '*.tgz'      ; tar -zxf $f
        case '*.xz'       ; unxz $f
        case '*.zip' '*.ZIP' ; unzip $f
        case '*.pax'      ; cat $f | pax -r
        case '*.pax.Z'    ; uncompress $f --stdout | pax -r
        case '*.Z'        ; uncompress $f
        case '*'          ; echo "'$f' cannot be extracted/mounted via extract()"
    end
end
