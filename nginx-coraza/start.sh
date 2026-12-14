#!/bin/bash
set -e

# TODO: Start Fail2ban in background
# fail2ban-server -c /etc/fail2ban-custom -b

# Substitute environment variables of /config/nginx/nginx-custom.conf
defined_envs=$(printf '${%s} ' $(awk "END { for (name in ENVIRON) { print ( name ~ /${filter}/ ) ? name : \"\" } }" < /dev/null ))
envsubst "${defined_envs}" < "/config/nginx/nginx-custom.conf" > "/config/nginx/nginx.conf"

# Start the original container entrypoint
exec /entrypoint.sh "$@"
