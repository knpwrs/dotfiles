function duu --description 'Disk usage for a single path (human-readable total)'
    du -hd0 $argv[1] | cut -f1
end
