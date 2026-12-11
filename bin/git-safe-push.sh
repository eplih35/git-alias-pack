#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: git-safe-push.sh [options]

Push the current branch without allowing a plain force push.

Options:
  --remote <name>          remote to push to (default: origin)
  --branch <name>          branch to push (default: current branch)
  --force-with-lease       allow a lease-protected force push on feature branches
  --dry-run                ask git for a dry run
  -h, --help               show this help
USAGE
}

die() { printf 'git-safe-push: %s\n' "$*" >&2; exit 1; }

remote=origin
branch=""
lease=0
dry_run=0

while (($# > 0)); do
  case "$1" in
    --remote)
      [[ $# -ge 2 ]] || die "--remote needs a value"
      remote=$2
      shift 2
      ;;
    --branch)
      [[ $# -ge 2 ]] || die "--branch needs a value"
      branch=$2
      shift 2
      ;;
    --force-with-lease)
      lease=1
      shift
      ;;
    --dry-run)
      dry_run=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    --force|-f)
      die "plain force push is blocked; use --force-with-lease on a feature branch"
      ;;
    *)
      die "unknown option: $1"
      ;;
  esac
done

if [[ -z "$branch" ]]; then
  branch=$(git symbolic-ref --quiet --short HEAD) || die "cannot read the current branch"
fi

case "$branch" in
  main|master|release/*)
    if ((lease)); then
      die "lease force push is blocked on protected branch: $branch"
    fi
    ;;
esac

push_args=(push "$remote" "$branch")
if ((lease)); then
  push_args+=(--force-with-lease)
fi
if ((dry_run)); then
  push_args+=(--dry-run)
fi

printf 'running: git'
printf ' %q' "${push_args[@]}"
printf '\n'
git "${push_args[@]}"
