#!/bin/bash
# Renders the chezmoi templates for each OS, answering yes and then no to the
# prompts, and checks them along with the files that aren't templates: shell
# scripts with shellcheck, zsh files with zsh -n, PowerShell with its parser,
# TOML, YAML and git config syntax, Markdown with rumdl, the GitHub workflows
# with actionlint and zizmor, and that dot_vimrc loads in vim and vim.tiny (vi
# without +eval) without errors. Needs chezmoi, zsh, and the tools in mise.toml.
# zizmor runs its online audits only with GH_TOKEN, which CI sets.
set -euo pipefail
cd "$(dirname "$0")/.."

out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT

toml() {  # toml FILE
    python3 -c 'import sys, tomllib; tomllib.load(open(sys.argv[1], "rb"))' "$1"
}

ps1() {  # ps1 FILE
    # shellcheck disable=SC2016  # PowerShell expands these
    SCRIPT="$1" pwsh -NoProfile -Command '
        $errors = $null
        [void][System.Management.Automation.Language.Parser]::ParseFile($env:SCRIPT, [ref]$null, [ref]$errors)
        $errors | ForEach-Object { Write-Error $_.ToString() }
        exit $errors.Count'
}

check() {  # check OS TEMPLATE RENDERED
    case $2 in
        *.sh.tmpl) [ "$1" = windows ] || shellcheck "$3" ;;
        *.ps1.tmpl) [ "$1" != windows ] || ps1 "$3" ;;
        *.toml.tmpl | .chezmoiexternal.toml) toml "$3" ;;
        *.yaml.tmpl | *.yml.tmpl) yq . "$3" >/dev/null ;;
        dot_config/git/config.tmpl) git config --file "$3" --list >/dev/null ;;
    esac
}

# The prompts change unrelated files, so answering all of them yes and then all
# of them no renders every branch
for os in linux darwin windows; do
    # Home folders without the age key, so that the decrypt scripts render
    case $os in
        linux) home=/home/lint ;;
        darwin) home=/Users/lint ;;
        windows) home=C:/Users/lint ;;
    esac
    for answer in true false; do
        echo "# $os, answers: $answer"
        chezmoi=(chezmoi --source . --override-data "{\"chezmoi\":{\"os\":\"$os\",\"homeDir\":\"$home\"},\"apps\":$answer,\"encryption\":$answer}")
        for template in $(git ls-files '*.tmpl' .chezmoiexternal.toml .chezmoiignore); do
            rendered="$out/$os-$answer/${template%.tmpl}"
            mkdir -p "$(dirname "$rendered")"
            if [ "$template" = .chezmoi.yaml.tmpl ]; then
                "${chezmoi[@]}" execute-template --init \
                    --promptBool "Decrypt the encrypted files with the key passphrase=$answer" \
                    --promptBool "Install the desktop apps=$answer" \
                    <"$template" >"$rendered"
            else
                "${chezmoi[@]}" execute-template <"$template" >"$rendered"
            fi
            check "$os" "$template" "$rendered"
        done
    done
done

echo "# files that aren't templates"
# zsh scripts get zsh -n instead of shellcheck, which doesn't support zsh
zsh_scripts=(private_dot_claude/hooks/executable_notify.sh)
git ls-files -z '*.sh' "${zsh_scripts[@]/#/:!:}" | xargs -0 shellcheck
for file in dot_zshenv dot_zshrc dot_config/zsh/*.zsh "${zsh_scripts[@]}"; do
    zsh -n "$file"
done
for file in $(git ls-files '*.ps1'); do
    ps1 "$file"
done
for file in $(git ls-files '*.toml' '*.lock' ':!:.chezmoiexternal.toml'); do
    toml "$file"
done

echo "# Markdown"
git ls-files -z '*.md' | xargs -0 rumdl check

echo "# GitHub workflows"
# actionlint also runs shellcheck on the workflow's scripts
actionlint
if [ -n "${GH_TOKEN:-}" ]; then
    zizmor --quiet .github
else
    zizmor --quiet --offline .github
fi

echo "# dot_vimrc, in the Vims that are installed, including vi without +eval"
for vim in vim vim.tiny; do
    command -v "$vim" >/dev/null 2>&1 || continue
    # -es exits with 1 after an error, and -V1 shows the errors. Undo files go to $out
    if ! XDG_STATE_HOME="$out" "$vim" -N -u dot_vimrc -i NONE -es '+qa!' </dev/null; then
        XDG_STATE_HOME="$out" "$vim" -N -u dot_vimrc -i NONE -es -V1 '+qa!' </dev/null || true
        echo "$vim has errors loading dot_vimrc" >&2
        exit 1
    fi
done
