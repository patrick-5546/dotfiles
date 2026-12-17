# dotfiles

My cross-platform, cross-shell configuration files and installation scripts managed with [chezmoi](https://www.chezmoi.io/):

- Zsh on Ubuntu 22.04 or later, including in WSL 2
- Zsh on macOS (Apple silicon)
- PowerShell 7 on Windows 11 (x64)

## Highlights

Documentation for my setup can be found on my notes website: [Setup](https://patrick-5546.github.io/notes/setup/).

The files I think are most notable are listed below:

- Neovim configuration, based off [LazyVim](https://www.lazyvim.org): [`dot_config/nvim`](./dot_config/nvim)
- Vim configuration that mirrors the Neovim one, with the same keymaps, options and theme where Vim has them, but
  no plugins: [`dot_vimrc`](./dot_vimrc)
  - Loads without errors in any Vim from 7.4 on, even the vi of minimal installs, which lacks scripting
  - Copy it to machines without the dotfiles with
    `curl -fsSL https://raw.githubusercontent.com/patrick-5546/dotfiles/main/dot_vimrc -o ~/.vimrc`
- Tmux configuration: [`dot_config/tmux`](./dot_config/tmux)
  - Integrated with Neovim and Vim: uses the same theme, seamless navigation between tmux and their splits
  - Plugins are installed with [tpm](https://github.com/tmux-plugins/tpm) whenever the configuration changes
- Installation scripts: improve and standardize the CLI across operating systems. chezmoi reruns each one only when
  it changes
  - CLI tools are installed and updated with [mise](https://mise.jdx.dev), with their versions pinned in its
    lockfile: [`dot_config/mise`](./dot_config/mise)
  - Desktop apps are listed once for macOS and Windows:
    [`.chezmoidata/desktop-apps.toml`](./.chezmoidata/desktop-apps.toml)
  - The macOS settings, and the desktop apps', that differ from their defaults are set with `defaults`:
    [`run_onchange_after_set-defaults-macos.sh.tmpl`](./.chezmoiscripts/run_onchange_after_set-defaults-macos.sh.tmpl).
    The apps still ask for their permissions, such as Accessibility, when you first open them
- Encryption: files with sensitive information are
  [encrypted](https://www.chezmoi.io/user-guide/frequently-asked-questions/encryption/) with age
- CI: lints the templates for each OS, the Markdown and the workflow, and checks that the Vim configuration loads in
  Vim and vi. It also installs the dotfiles on fresh Ubuntu, macOS and Windows machines and checks that Neovim is
  ready to use: [`.github/workflows/ci.yml`](./.github/workflows/ci.yml). Run the lint locally with
  [`.github/lint.sh`](./.github/lint.sh)
- Configuration files for software that is not managed with chezmoi: [`reference_dotfiles`](./reference_dotfiles)

## Installation

1. Install the prerequisites
    - Ubuntu: [curl](https://curl.se/download.html), to install chezmoi. chezmoi installs git, zsh and the other
      packages it needs with apt

    - macOS: git, from the Xcode Command Line Tools: `xcode-select --install`. If you're installing the desktop apps,
      sign in to the App Store, which some of them come from

    - Windows: PowerShell 7, which the profile and chezmoi's scripts run in, and Git, which chezmoi, Neovim and yazi
      use. Install them with winget:

      ```text
      winget install --exact --id Microsoft.PowerShell --source winget
      winget install --exact --id Git.Git --source winget
      ```

    - Optional, on Ubuntu and macOS: [Google Chrome](https://www.google.com/chrome/), which draws the Mermaid diagrams
      in Neovim

2. Install chezmoi in `~/.local/bin`, pulling and applying the latest changes. On Ubuntu and macOS:

    ```text
    sh -c "$(curl -fsLS get.chezmoi.io)" -- -b "$HOME/.local/bin" init --apply patrick-5546
    ```

   On Windows, in a new PowerShell 7 terminal:

    ```text
    iex "&{$(irm 'https://get.chezmoi.io/ps1')} -b '~/.local/bin' -- init --apply patrick-5546"
    ```

    - `chezmoi init` asks:
        - Whether to decrypt the encrypted files with the key passphrase. Answer no if you don't have the passphrase
        - On macOS and Windows, whether to install the [desktop apps](./.chezmoidata/desktop-apps.toml). It skips
          the ones that are already installed

      It saves the answers in `~/.config/chezmoi/chezmoi.yaml`. Run `chezmoi init --prompt` to answer again

    - Then chezmoi's scripts install what's missing. Enter your password, or allow the installers that ask for
      administrator rights, when they ask
        - The packages that the dotfiles and Neovim need: with apt on Ubuntu, and gcc ([WinLibs](https://winlibs.com))
          and Python with winget on Windows. On Ubuntu and macOS, zsh becomes your login shell
        - mise in `~/.local/bin`, and the tools in its config. On Windows, it adds `~\.local\bin` to your Path
        - `gh auth login`, if you aren't logged in to GitHub. git gets its GitHub credentials from gh
        - The desktop apps: with Homebrew on macOS, which it installs first if it's missing, and winget on Windows

    - On Windows, if Documents is in OneDrive, PowerShell looks for its profile there instead of in `~\Documents`,
      where chezmoi puts it. Add a profile there that loads chezmoi's:

      ```text
      New-Item -Force $PROFILE -Value '. "$HOME\Documents\PowerShell\Microsoft.PowerShell_profile.ps1"'
      ```

    - Open a new terminal to start using them, or log out and back in if it doesn't start zsh

3. Keep everything up to date

    ```text
    chezmoi update                 # pull and apply the latest changes
    mise upgrade                   # upgrade the tools, which updates mise.lock
    chezmoi add ~/.config/mise     # save mise.lock, then commit and push it
    chezmoi upgrade                # upgrade chezmoi
    ```

    - If chezmoi says that the config file template has changed, run `chezmoi init --apply`. It asks only the
      questions you haven't answered yet
    - mise updates itself once a week. Like `mise upgrade`, it skips releases from the last 7 days
    - Update the tmux plugins with `~/.config/tmux/plugins/tpm/bin/update_plugins all`, since `chezmoi apply` only
      installs them
    - To roll back an upgrade, revert its commit in the source directory (`chezmoi cd`) and run `chezmoi apply`
    - Upgrade everything else with the OS's package managers: `sudo apt upgrade` on Ubuntu, `brew upgrade` and the
      App Store on macOS, and winget or UniGetUI on Windows

4. Optional: install the other software I've used, listed in
   [`reference_dotfiles/software.md`](./reference_dotfiles/software.md)
