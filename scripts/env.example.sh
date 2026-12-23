# Copy to scripts/env.local.sh and fill in. That copy is git-ignored: keep every
# real value out of tracked files (scripts/check_no_secrets.sh enforces this).

REMOTE_HOST=                          # machine with VCS
REMOTE_PORT=22
REMOTE_USER=
REMOTE_CTL=$HOME/.ssh/cm-i2c-uvm      # socket of the shared SSH connection
REMOTE_DIR=/tmp/i2c-uvm-$USER         # must be under /tmp; contents are disposable
SNPS_LICENSE=                         # port@server
