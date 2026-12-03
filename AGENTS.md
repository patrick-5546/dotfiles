# Agent instructions

This is the source directory of my dotfiles, which chezmoi applies to the home folder. Read `README.md` before changing
anything. Keep comments and docs short: a comment says why, where the code doesn't show it, and each thing is said in
one place.

- A file's name in [chezmoi's source state](https://www.chezmoi.io/reference/source-state-attributes/) says where and
  how chezmoi applies it. A file that's for this repository rather than the home folder goes in `.chezmoiignore`,
  unless its name starts with a dot.
- Don't run `chezmoi apply` or `chezmoi init`, which change the home folder, unless asked.
- Never commit a secret in plain text: `chezmoi add --encrypt` encrypts a file with age.
- Before finishing, run `.github/lint.sh`. If a check's tool is missing, say which checks did not run.
- A commit's subject names the area it changes, then says what changes, in the imperative and without a final period,
  such as "nvim: save sessions only when Neovim starts without files". Pull requests are squash-merged, so a pull
  request's title is written as one.
- Push fixes for review comments as new commits, and reply to each comment. Don't amend or force-push a branch under
  review unless the owner agrees. The owner merges pull requests.
