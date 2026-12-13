#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)

fail() {
  printf 'check-config: %s\n' "$*" >&2
  exit 1
}

pass() {
  printf 'ok: %s\n' "$*"
}

for file in .gitconfig git/aliases.gitconfig bin/git-safe-push.sh; do
  [[ -f "$root/$file" ]] || fail "missing $file"
done
pass "required files exist"

include_path=$(git config --file "$root/.gitconfig" --get include.path)
[[ "$include_path" == "git/aliases.gitconfig" ]] || fail "unexpected include path: $include_path"
pass "include path points at the alias file"

for alias_name in st co lg unstage push-safe push-lease; do
  git config --file "$root/git/aliases.gitconfig" --get "alias.$alias_name" >/dev/null || fail "missing alias: $alias_name"
done
pass "required aliases are present"

bash -n "$root/bin/git-safe-push.sh"
bash -n "$root/tests/check-config.sh"
pass "shell syntax is valid"

if "$root/bin/git-safe-push.sh" --force >/dev/null 2>&1; then
  fail "plain force push was not rejected"
fi
pass "plain force push is rejected"

if "$root/bin/git-safe-push.sh" --branch main --force-with-lease >/dev/null 2>&1; then
  fail "lease force push on main was not rejected"
fi
pass "protected branch lease push is rejected"

if ! "$root/bin/git-safe-push.sh" --help | grep -q -- '--force-with-lease'; then
  fail "help output is missing the lease flag"
fi
pass "help output lists the lease flag"

printf 'all checks passed\n'
