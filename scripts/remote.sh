#!/usr/bin/env bash
# Run a sim/Makefile target on the VCS machine and bring the results back.
#
#   scripts/remote.sh <make-target> [VAR=value ...]
#
# Uses an SSH connection the user has already opened; it never asks for a
# password. The copy on the server is disposable: it is rebuilt on every run.
#
# Exit: 0 make succeeded        1 make failed
#       2 no shared connection  3 scripts/env.local.sh missing or unusable
#       4 copying files failed  64 usage
set -euo pipefail

ctl_override=${REMOTE_CTL:-}
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
env_file=$root/scripts/env.local.sh

if [ $# -lt 1 ]; then
  echo "usage: scripts/remote.sh <make-target> [VAR=value ...]" >&2
  exit 64
fi
if [ ! -f "$env_file" ]; then
  echo "remote.sh: $env_file not found; copy scripts/env.example.sh and fill it in" >&2
  exit 3
fi
# shellcheck source=/dev/null
. "$env_file"
REMOTE_CTL=${ctl_override:-${REMOTE_CTL:-}}

for name in REMOTE_HOST REMOTE_PORT REMOTE_USER REMOTE_CTL SNPS_LICENSE; do
  if [ -z "${!name:-}" ]; then
    echo "remote.sh: $name is empty in $env_file" >&2
    exit 3
  fi
done
# Files are deleted under this path when syncing, so accept only a directory
# of its own below /tmp.
if ! [[ ${REMOTE_DIR:-} =~ ^/tmp/[A-Za-z0-9_][A-Za-z0-9_.-]*$ ]]; then
  echo "remote.sh: REMOTE_DIR must be a directory directly under /tmp, got '${REMOTE_DIR:-}'" >&2
  exit 3
fi

target=$REMOTE_USER@$REMOTE_HOST
ssh_opts=(-p "$REMOTE_PORT" -o "ControlPath=$REMOTE_CTL" -o ControlMaster=no
          -o BatchMode=yes -o ConnectTimeout=10)

no_connection() {
  cat >&2 <<MSG
remote.sh: the shared SSH connection is not open. Log in once in a terminal:
  ssh -p $REMOTE_PORT -o ControlMaster=auto -o ControlPath=$REMOTE_CTL -o ControlPersist=4h $target
MSG
  exit 2
}
ssh "${ssh_opts[@]}" -O check "$target" >/dev/null 2>&1 || no_connection

# The directory is private to this account; refuse one that someone else owns.
rc=0
ssh "${ssh_opts[@]}" "$target" \
  "mkdir -p -m 700 '$REMOTE_DIR' && [ -O '$REMOTE_DIR' ] && [ ! -L '$REMOTE_DIR' ] && chmod 700 '$REMOTE_DIR'" || rc=$?
[ "$rc" -ne 255 ] || no_connection
[ "$rc" -eq 0 ] || { echo "remote.sh: cannot use $REMOTE_DIR on the server" >&2; exit 4; }

rsh="ssh -p $REMOTE_PORT -o ControlPath=$REMOTE_CTL -o ControlMaster=no -o BatchMode=yes -o ConnectTimeout=10"
# --no-perms: -a alone would give the directory the mode of the local folder
# and undo the 700 set above.
rsync -az --no-perms --delete -e "$rsh" \
  --exclude=/.git --exclude=/.superpowers --exclude=/_incoming --exclude=/docs \
  --exclude=/sim/out --exclude=/scripts/env.local.sh \
  "$root/" "$target:$REMOTE_DIR/" || { echo "remote.sh: sync to the server failed" >&2; exit 4; }

commit=$(git -C "$root" rev-parse --short HEAD 2>/dev/null || echo nogit)
if [ "$commit" != nogit ] && [ -n "$(git -C "$root" status --porcelain)" ]; then
  commit=$commit-dirty
fi

# A login shell puts the Synopsys tools in PATH. make must not read stdin,
# which carries this script.
make_args=$(printf ' %q' "$@" "COMMIT=$commit")
rc=0
ssh "${ssh_opts[@]}" "$target" 'bash -l -s' <<REMOTE || rc=$?
cd '$REMOTE_DIR/sim' || exit 1
export SNPSLMD_LICENSE_FILE='$SNPS_LICENSE'
nice -n 10 make$make_args </dev/null
REMOTE
[ "$rc" -ne 255 ] || no_connection

# Logs are needed most when make failed, so fetch before reporting the result.
mkdir -p "$root/sim/out"
rsync -az -e "$rsh" \
  --exclude=csrc --exclude='simv*' --exclude=ucli.key --exclude='flex*.log' \
  "$target:$REMOTE_DIR/sim/out/" "$root/sim/out/" \
  || { echo "remote.sh: fetching sim/out failed (make exit $rc)" >&2; exit 4; }

[ "$rc" -eq 0 ] || { echo "remote.sh: make failed; logs are in sim/out/" >&2; exit 1; }
