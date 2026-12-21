function gloc --description 'Shallow-clone a repo and run tokei on it'
    set -l tmp (mktemp -u)
    git clone --depth 1 $argv[1] $tmp
    tokei --sort code $tmp
    rm -rf $tmp
end
