# Ken Powers' Dotfiles

These are my configuration files. Take a look at how I configure my shell and
feel free to use ideas or suggest improvements.

## Installation

1. Clone this repository to `$HOME/.dotfiles`.
1. Follow the instructions in the `etc` directory to set up system settings.
1. Run `./install.sh`.
1. Optionally follow the instructions in [`./vendor/packages`] to install
   packages I use on a regular basis.

## Structure

Everything in `home` is linked to `$HOME/.$file`. Old links are overridden /
updated and dead links are deleted. `lib` contains any files which should not
necessarily be linked to in `$HOME`. `etc` contains configuration miscellaneous
tools. `vendor` contains subtrees for external repositories.

## Other Tips

### `tmux`

* In `tmux` press `C-a C-s` to save your tmux session
* In `tmux` press `C-a C-r` to restore your tmux session

### Xcode

If you need to accept the xcode license at any point for some reason:

```sh
sudo xcodebuild -license
```

### Not Ken?

If your name is not Ken Powers you will probably want to edit
[`./home/gitconfig`][gitc] to have your information. You can do this on your
own branch to make pulling upstream changes easier.

### Private Environment Variables

You can create a file at `home/env.local.sh` which will be `source`d by both
`home/zshenv` and fish (`home/config/fish/conf.d/env.fish`). `*.local.*` is in
the global gitignore (`home/gitignore_global`), so once `./install.sh` has linked
it you don't have to worry about sensitive data being committed to the
repository.

Since both shells read it, keep it to `export NAME=value` lines, which zsh and
fish both understand. Avoid `${VAR}`, `VAR=value` without `export`, and other
syntax only one shell supports. Shell-specific settings can go in
`~/.env.local.zsh` or `~/.env.local.fish`, which load afterwards.

Some scripts expect these variables to be set there:

| Variable     | Used by                | Example                               |
| ------------ | ---------------------- | ------------------------------------- |
| `WORK_EMAIL` | `home/bin/calls-today` | `export WORK_EMAIL="you@example.com"` |

`calls-today` uses `WORK_EMAIL` as the name of the calendar to read, which
matches how Calendar.app names Google Workspace calendars. Set
`CALLS_TODAY_CALENDAR` to override it.

### Private Rex Patterns

In Rex, `cmd+o` opens and `shift+cmd+f` copies things found on screen. To make
them find more, create `home/config/rex/patterns.local.lua`, which is ignored by
git, then run `rex config reload`:

```lua
return {
  {
    pattern = "%f[%w]%u%u+%-%d+%f[%W]", -- ABC-123
    kind    = "Linear issue",
    url     = "https://linear.app/your-workspace/issue/%0",
  },
}
```

`load_patterns` in `home/config/rex/init.lua` describes the fields.

### Recruiters Love Him!

![Top 10%!](./etc/recruiters.png)

[Homebrew]: http://brew.sh/ "Homebrew"
[`./vendor/packages`]: vendor/packages "./vendor/packages"
[gitc]: ./home/gitconfig "gitconfig"
