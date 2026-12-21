function mvd --description 'mkdir a directory and move everything (except .git) into it'
    set -l dir $argv[1]
    mkdir $dir
    for item in *
        if test "$item" != "$dir"; and test "$item" != .git
            mv $item $dir/
        end
    end
end
