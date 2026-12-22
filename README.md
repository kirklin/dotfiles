# Kirk Lin's Dotfiles

Sets up a Mac the way I like it: apps, command-line tools, Zsh, Node.js, Rust and macOS settings. It looks at what the Mac already has and installs only what is missing, so it works on a new Mac as well as on one in use, and can be run again at any time.

It needs nothing but what macOS comes with.

## New Mac

```bash
curl -fsSL https://raw.githubusercontent.com/kirklin/dotfiles/main/setup.sh | bash
```

This downloads the repository to `~/Code/projects/dotfiles` and opens a menu. What is missing is already selected: press <kbd>return</kbd> to start, or choose with the arrow keys and <kbd>space</kbd>.

Homebrew and some apps ask for your login password. Sign in to the App Store first if you want apps from there.

## Usage

```bash
./setup.sh                # choose from a menu
./setup.sh node rust      # only these steps
./setup.sh --all          # every step
./setup.sh --check        # report what is missing and change nothing
./setup.sh --mirror       # download Homebrew and its packages from a mirror in China
```

Every step is a script of its own, and runs without the others too:

| Step       | What it does                                                                   |
| ---------- | ------------------------------------------------------------------------------ |
| `folders`  | Creates `~/Code/projects`, `forks`, `repros` and `archive`, and `~/go`          |
| `homebrew` | Installs Homebrew and Apple's Command Line Tools                               |
| `tools`    | Command-line tools                                                             |
| `apps`     | Apps                                                                           |
| `fonts`    | Fonts                                                                          |
| `store`    | App Store apps                                                                 |
| `shell`    | Oh My Zsh, its plugins, and links from `~` to the files in `home/`             |
| `node`     | The latest LTS release of Node.js through nvm, and global packages             |
| `rust`     | The stable Rust toolchain through rustup                                       |
| `macos`    | Settings for the trackpad, Finder, the Dock, typing, dialogs and screenshots   |

```bash
./scripts/macos.sh --check
./scripts/macos.sh
```

The scripts speak Chinese or English, whichever comes first in System Settings. Set `DOTFILES_LANG` to `zh` or `en` to choose. Behind a proxy, set `https_proxy` before you start.

## Making it yours

- **Packages** are in the [`Brewfile`](./Brewfile), one a line. `./setup.sh --check` also names what is installed but not listed there.
- **macOS settings** are at the top of [`scripts/macos.sh`](./scripts/macos.sh), one call each.
- **Zsh** reads [`home/.zshrc`](./home/.zshrc) through a link, so changes to either show up in Git. Settings for one Mac only, such as a proxy or a mirror, belong in `~/.zshrc.local`, which stays out of the repository.
- **A new step** is a script in `scripts/` that defines `check` and `apply`, and its name in the `STEPS` of `setup.sh`. [`lib/step.sh`](./lib/step.sh) explains the two.

If `shell` finds a file where a link should go, it keeps it beside the link as `.zshrc.backup-<date>`.

## See also

- [kirklin/vscode-settings](https://github.com/kirklin/vscode-settings) - My VS Code settings
- [kirklin/eslint-config](https://github.com/kirklin/eslint-config) - My ESLint config
- [kirklin/boot-ts](https://github.com/kirklin/boot-ts) - My starter template for TypeScript libraries
