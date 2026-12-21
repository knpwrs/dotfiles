# forgit (mirrors the zinit block in zshrc). Uses the plugin zinit installs,
# so both shells share one checkout.
set -l _forgit_plugin $HOME/.local/share/zinit/plugins/wfxr---forgit/conf.d/forgit.plugin.fish
if status is-interactive; and test -f $_forgit_plugin
    set -g forgit_log flo
    set -g forgit_reflog frl
    set -g forgit_diff fgd
    set -g forgit_show fso
    set -g forgit_add fa
    set -g forgit_reset_head frh
    set -g forgit_ignore fgi
    set -g forgit_attributes fat
    set -g forgit_checkout_file fcf
    set -g forgit_checkout_branch fco
    set -g forgit_branch_delete fbd
    set -g forgit_checkout_tag fct
    set -g forgit_checkout_commit fcc
    set -g forgit_revert_commit frc
    set -g forgit_clean fcl
    set -g forgit_stash_show fss
    set -g forgit_stash_push fsp
    set -g forgit_cherry_pick fcp
    set -g forgit_rebase frb
    set -g forgit_blame fbl
    set -g forgit_fixup ffu
    source $_forgit_plugin
end
