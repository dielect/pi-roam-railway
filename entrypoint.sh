#!/bin/bash
set -euo pipefail

export HOME=/data
export ROAM_HOST="${RAILWAY_PUBLIC_DOMAIN:-localhost}"

# The volume is mounted as root's.
mkdir -p /data
[ "$(stat -c %u /data)" = 1000 ] || chown pi:pi /data
chmod 0700 /data
cd /data

stop() {
  trap - TERM INT
  gosu pi pi-roam stop || true
  [ -z "${caddy:-}" ] || kill "$caddy" 2>/dev/null || true
  exit 0
}
trap stop TERM INT

update() {
  local script=/tmp/roam-install.sh
  gosu pi curl -fsSL -m 60 https://pi.dev/roam/install.sh -o "$script" \
    && gosu pi mkdir -p /data/.roam-latest/home \
    && gosu pi env HOME=/data/.roam-latest/home XDG_DATA_HOME=/data/.roam-latest \
         timeout 300 sh "$script" --yes --no-enroll >/tmp/roam-install.log 2>&1
}

export ROAM_VERSION="${ROAM_VERSION:-tested}"
case "$ROAM_VERSION" in
  tested) ;;
  latest)
    echo "ROAM_VERSION=latest: checking for the latest Pi Roam release..."
    update || { tail -n 5 /tmp/roam-install.log 2>/dev/null || true; echo "Update failed, using the version already here."; }
    ;;
  *) echo "ROAM_VERSION must be \"tested\" or \"latest\", not \"$ROAM_VERSION\""; exit 1 ;;
esac

echo "Starting Pi Roam $(gosu pi pi-roam --version) ($ROAM_VERSION)..."
gosu pi pi-roam start 2>&1 >/dev/null
gosu pi caddy run --config /etc/caddy/Caddyfile --adapter caddyfile &
caddy=$!
until curl -fsS -m 5 -o /dev/null "http://127.0.0.1:${PORT:-8080}/healthz" 2>/dev/null; do
  kill -0 "$caddy" 2>/dev/null || { echo "Caddy did not start"; exit 1; }
  sleep 1
done

link="$(roam-link || true)"
echo "Pi Roam is ready."
if [ -n "$link" ]; then
  echo "OPEN THIS LINK TO SIGN IN (one use, valid 10 minutes, keep it private):"
  echo "$link"
  echo "Expired? Restart the service for a new link."
else
  echo "No sign-in link: check that the service has a public domain, then redeploy."
fi

# Pi Roam's supervisor restarts it after a crash; give up, and let Railway restart us, only if it stays down.
failed=0
while kill -0 "$caddy" 2>/dev/null; do
  sleep 15 & wait $! || true
  if curl -fsS -m 10 -o /dev/null "http://127.0.0.1:${PORT:-8080}/healthz"; then failed=0; else failed=$((failed + 1)); fi
  [ "$failed" -lt 8 ] || { echo "Pi Roam has not answered for 2 minutes"; gosu pi pi-roam stop || true; exit 1; }
done
exit 1
