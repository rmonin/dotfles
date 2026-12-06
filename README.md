# dotfles

![Feature image](https://repository-images.githubusercontent.com/742217560/0ff84823-23e7-4ab4-97b1-f10a111b47da)

My macOS configuration files, managed with [GNU Stow](https://www.gnu.org/software/stow/) and heavily inspired by Brandon Invergo's [article](https://brandon.invergo.net/news/2012-05-26-using-gnu-stow-to-manage-your-dotfiles.html). The files follow the [XDG Base Directory](https://specifications.freedesktop.org/basedir-spec/latest/) layout when the tool supports it.

The files work alone, with Stow only. My Ansible playbook `workstation-playbook` clones this repository and calls Stow, but you do not need it.

The primary purpose of this project is to simplify the management of dotfiles: it organizes them into separate _packages_ and creates symbolic links to the right locations. It aims to provide a straightforward solution without excessive complexity.

For more information on managing dotfiles, you can explore other methods and resources at [dotfiles.github.io](https://dotfiles.github.io).

Feel free to customize and adapt these dotfiles to suit your preferences and workflow!

## Philosophy

Managing dotfiles can be tedious, especially when setting up a new installation. My goal here is to simplify this process by centralizing dotfiles in a single repository.

- **Simple approach** - Rather than relying on specialized dotfile managers like [YADM](https://yadm.io) or [chezmoi](https://www.chezmoi.io), which require learning new workflows and conventions, this project keeps dotfiles in their raw form, organized into directories by _package_. The path in a package is the path in `$HOME`.
- **Ease of maintenance** - Raw files are easy to read, to copy manually or to synchronize with tools like rsync. No template, no build step: what you see in the repository is what lands in `$HOME`.
- **Symbolic links with Stow** - GNU Stow creates symbolic links from the repository to the right locations in the home directory. A change in `$HOME` is a change in the repository, ready to commit.
- **No wrapper** - A small `.stowrc` file holds the defaults, so plain `stow` commands are enough. Native Stow options replace the old Makefile: dry run, restow, unstow and adoption of existing files.
- **Safe without the tools** - A shell line that needs a tool checks first that the tool exists. The files work on a machine where some tools are not installed.

By adopting a _Keep It Simple, Stupid_ (KISS) approach, I aim to provide a straightforward and effective solution for managing dotfiles, easy to use and to maintain.

## Structure

Each top-level folder is a _package_, usually one per tool. In a package, the path of a file is its path in `$HOME`: remove the package name and you get the target.

```
dotfles/
├─ git/
│  ╰─ .config/
│     ╰─ git/
│        ├─ config          → ~/.config/git/config
│        ╰─ ignore          → ~/.config/git/ignore
├─ vim/
│  ╰─ .config/
│     ╰─ vim/
│        ╰─ vimrc           → ~/.config/vim/vimrc
╰─ zsh/
   ├─ .zshenv               → ~/.zshenv
   ╰─ .config/
      ╰─ zsh/
         ├─ .zprofile       → ~/.config/zsh/.zprofile
         ╰─ .zshrc          → ~/.config/zsh/.zshrc
```

With one package per tool, you can link only the tools that you use: `stow git zsh`.

<details><summary><b>Other way: one package for everything</b></summary>

You can also put all files in one _package_ (for example `configs`) and link it with `stow configs`. It is simpler, but you cannot select the tools.

```
dotfles/
╰─ configs/
   ├─ .zshenv
   ╰─ .config/
      ├─ git/
      │  ╰─ config
      ├─ vim/
      │  ╰─ vimrc
      ╰─ zsh/
         ╰─ .zshrc
```

</details>

### Why not `--dotfiles`

Since version 2.4.0, Stow `--dotfiles` works also with folders: `zsh/dot-config/zsh/dot-zshrc` becomes `~/.config/zsh/.zshrc`. The files are then visible in the repository without `ls -a`. This repository does not use it:

- The path in the repository is no longer the path in `$HOME`. You must translate each `dot-` segment, to find a file (`find . -name .zshrc` finds nothing) and to add one.
- Editors and GitHub recognize a file by its name (`.zshrc`, `.gitconfig`). With `dot-zshrc`, there is no syntax highlighting.

## Usage

Install Stow and clone the repository:

```shell
brew install stow
git clone git@github.com:rmonin/dotfles.git ~/.dotfiles
cd ~/.dotfiles
```

The `.stowrc` file sets the target (`$HOME`) and `--no-folding`: Stow creates real folders and links only the files. Run Stow from the repository root.

```shell
stow -n -v zsh git   # Dry run: show what Stow does
stow zsh git         # Link some packages
stow -R zsh          # Restow: also remove links to deleted files
stow -D zsh          # Unstow: remove the links
```

### A file exists already

Stow stops and changes nothing when a target file exists and is not a link. You have two choices:

- `stow --adopt zsh`: Stow moves your file into the repository and links it. Then `git diff` shows the differences. `git checkout -- zsh` restores the repository version. Use `--adopt` only on a clean working tree.
- `bak ~/.zshrc && rm ~/.zshrc`, then `stow zsh`: keep a timestamped copy first.

## Secrets and client configuration

This repository is public. It contains no secret and no client name.

Client SSH hosts and Git identities are written outside Git at install time:

- `~/.ssh/config.d/<client>.conf`: one file per client, loaded by `Include config.d/*.conf`. A backup copy (`<client>.conf.bak-...`) is not loaded.
- `~/.config/git/clients.inc`: one `[includeIf "gitdir/i:~/Devel/<Client>/"]` block per client. Git ignores a missing file.

SSH private keys stay in Proton Pass. The Proton Pass SSH agent gives them to SSH.

## Resources

- [XDG - Base Directory Specification](https://gist.github.com/roalcantara/107ba66dfa3b9d023ac9329e639bc58c)
- [ArchWiki - XDG Base Directory](https://wiki.archlinux.org/title/XDG_Base_Directory)
- [Debian Wiki - DotFilesList](https://wiki.debian.org/DotFilesList)
- [zsh history file](https://unix.stackexchange.com/questions/654663/problem-with-zsh-history-file)
- [Move all your dotfiles into XDG directories](https://superuser.com/questions/874901/what-are-the-step-to-move-all-your-dotfiles-into-xdg-directories)

## License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file.
