#!/bin/bash
set -e

# TODO: Start Fail2ban in background
# fail2ban-server -c /etc/fail2ban-custom -b

# Start the original container entrypoint
exec /entrypoint.sh "$@"
