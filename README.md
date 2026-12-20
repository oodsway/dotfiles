# oodsway dotfiles

Personal dotfiles and management script for Linux (`bash`, `tmux`, and `vim`). You are free to use and modify.

## Included Files

* `.bash_aliases` — Custom command aliases
* `.bash_functions` — Custom shell functions
* `.bashrc` — Bash shell configuration
* `.tmux.conf` — `tmux` terminal multiplexer configuration
* `.vimrc` — `vim` editor configuration
* `dotfiles` — Management script to link, unlink, and check the status of dotfiles in `~/`

## Setup

1. Clone the repository into your home directory:
   ```bash
   git clone https://github.com/oodsway/dotfiles.git ~/dotfiles
   ```

2. *(Optional)* Symlink the `dotfiles` script into `~/bin` so it can be run from any directory:
   ```bash
   ln -s ~/dotfiles/dotfiles ~/bin/dotfiles
   ```

3. Link the dotfiles to `~/`:
   ```bash
   ~/dotfiles/dotfiles -l
   # Or, if symlinked into ~/bin:
   dotfiles -l
   ```

## Usage

```text
dotfiles [OPTION]

  -l, --link      Backup existing regular files (.dtbak) and create symlinks
  -u, --unlink    Remove symlinks pointing to ~/dotfiles and restore .dtbak
  -s, --status    Show current link and backup status
  -h, --help      Display help message
```

### Notes

* Existing regular files in `~/` are backed up with a `.dtbak` suffix before symlinking (e.g., `~/.bashrc.dtbak`) and restored if unlinked with `-u`.
* The `dotfiles` script must reside inside the `dotfiles` directory, though it can be invoked via a symlink in `~/bin`.
* Inspired by [Lawrence Systems' dotfiles](https://github.com/lawrencesystems/dotfiles).
