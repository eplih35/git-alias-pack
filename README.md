# git-alias-pack

A small pack of git aliases plus a wrapper that stops accidental plain force pushes. It is meant for junior developers who want shorter commands without giving up a safety net.

## Quick start

Clone the pack somewhere you keep dotfiles, then include its alias file from your main git config.

```sh
git clone https://github.com/eplih35/git-alias-pack.git ~/.dotfiles/git-alias-pack
git config --global include.path ~/.dotfiles/git-alias-pack/git/aliases.gitconfig
```

Check that git can read the aliases:

```sh
git config --global --get-regexp '^alias\.'
```

The repository also ships a root `.gitconfig` include example. Copy that pattern if you prefer to keep the pack inside a larger dotfiles repository.

## Commands and flags

The `git-safe-push.sh` wrapper is the part with flags. Run it from the repository you want to push.

| Flag | Meaning |
| --- | --- |
| `--remote <name>` | Remote to push to. Defaults to `origin`. |
| `--branch <name>` | Branch to push. Defaults to the current branch. |
| `--force-with-lease` | Allow a lease-protected force push on a feature branch. |
| `--dry-run` | Print the command and ask git for a dry run. |
| `-h`, `--help` | Print usage and exit. |

Plain `--force` and `-f` are always rejected. `main`, `master`, and branches under `release/` reject even `--force-with-lease`. Feature branches can use the lease option when a history rewrite is intentional.

Exit status is 0 when git push succeeds, 1 when the guard rejects a command, and git's own status otherwise.

Example output:

```text
$ bin/git-safe-push.sh --branch feature/login --force-with-lease
running: git push origin feature/login --force-with-lease
```

## Alias examples

| Alias | Runs |
| --- | --- |
| `git st` | `git status -sb` |
| `git lg` | compact graph log |
| `git unstage <path>` | `git restore --staged <path>` |
| `git push-safe` | the safe push wrapper |
| `git push-lease` | the wrapper with `--force-with-lease` |

## Tests

Run the local checks without touching a remote:

```sh
bash tests/check-config.sh
```

The test script checks the include path, required aliases, shell syntax, and the guard's refusal paths.
