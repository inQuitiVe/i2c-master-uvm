#!/usr/bin/env bash
# Block commits that would publish the lab host, account or license server.
#
# The values come from scripts/env.local.sh, which is git-ignored. Simulator
# logs print the short machine name, so the first label of each host name is
# searched as well as the full value. Both the staged content and the working
# copy of tracked files are searched, ignoring case.
#
# Exit: 0 nothing found, 1 a private value would be published.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

env_file=scripts/env.local.sh

if git ls-files --error-unmatch "$env_file" >/dev/null 2>&1; then
  echo "check_no_secrets: $env_file is tracked by git; run: git rm --cached $env_file" >&2
  exit 1
fi
if [ ! -f "$env_file" ]; then
  echo "check_no_secrets: warning: no $env_file, nothing to compare against" >&2
  exit 0
fi

# shellcheck source=/dev/null
. "$env_file"

# Print a value, and the first label of the host name in it.
expand_value() {
  local value=$1 host label
  [ -n "$value" ] || return 0
  printf '%s\n' "$value"
  host=${value##*@}
  label=${host%%.*}
  # Very short labels would match ordinary words.
  if [ "$label" != "$host" ] && [ "${#label}" -ge 4 ]; then
    printf '%s\n' "$label"
  fi
}

# grep exits 1 for "no match"; anything above that is a failed search, which
# must not be mistaken for a clean result.
search() {
  local rc=0
  "$@" || rc=$?
  [ "$rc" -le 1 ] || { echo "check_no_secrets: search failed: $1 $2" >&2; return 1; }
}

patterns=()
while IFS= read -r p; do
  [ -z "$p" ] || patterns+=(-e "$p")
done <<LIST
$(expand_value "${REMOTE_HOST:-}")
$(expand_value "${REMOTE_USER:-}")
$(expand_value "${SNPS_LICENSE:-}")
LIST

[ "${#patterns[@]}" -gt 0 ] || exit 0

staged=$(search git grep --cached -l -i -F "${patterns[@]}")
working=$(search git grep -l -i -F "${patterns[@]}")
names=$(git ls-files | search grep -i -F "${patterns[@]}")
found=$(printf '%s\n%s\n%s\n' "$staged" "$working" "$names" | sed '/^$/d' | sort -u)

if [ -n "$found" ]; then
  echo "check_no_secrets: private host, account or license value found in:" >&2
  printf '%s\n' "$found" | sed 's/^/  /' >&2
  exit 1
fi
