#!/bin/bash
# Prints a fresh one-time owner link (valid 10 minutes, replaces the previous one).
set -euo pipefail
host="${RAILWAY_PUBLIC_DOMAIN:-}"
[ -n "$host" ] || { echo "No public domain: generate one in the service's Networking settings, then redeploy." >&2; exit 1; }
as_pi=()
[ "$(id -u)" != 0 ] || as_pi=(gosu pi)
HOME=/data "${as_pi[@]}" pi-roam start 2>/dev/null \
  | grep -oE 'http://127\.0\.0\.1:8799/\S+' \
  | sed "s#http://127\.0\.0\.1:8799#https://$host#"
