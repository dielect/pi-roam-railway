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

bundled="$(cat /opt/roam/version)"
versions=/data/.roam-versions
wanted="${ROAM_VERSION:-$bundled}"

# Installs release $1 on the volume, unless it is there or in this image.
install_release() {
  [ "$1" != "$bundled" ] || return 0
  [ ! -x "$versions/$1/node_modules/.bin/pi-roam" ] || return 0
  echo "Installing Pi Roam $1..."
  rm -rf "$versions/.new"
  gosu pi mkdir -p "$versions/.new"
  gosu pi timeout 600 npm install --prefix "$versions/.new" --cache /tmp/npm-cache \
    --ignore-scripts --no-audit --no-fund --loglevel=error "@earendil-works/pi-roam@$1" || return 1
  rm -rf "${versions:?}/$1"
  mv "$versions/.new" "$versions/$1"
}

if [ "$wanted" = latest ]; then
  version="$(gosu pi timeout 60 npm view @earendil-works/pi-roam@latest version --cache /tmp/npm-cache 2>/dev/null || true)"
  if ! [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || ! install_release "$version"; then
    version="$(cat "$versions/last" 2>/dev/null || echo "$bundled")"
    [ -x "$versions/$version/node_modules/.bin/pi-roam" ] || version="$bundled"
    echo "Could not get the latest Pi Roam, staying on $version."
  fi
elif [[ "$wanted" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  version="$wanted"
  install_release "$version" || { echo "Could not install Pi Roam $version. Check that this release exists: https://www.npmjs.com/package/@earendil-works/pi-roam?activeTab=versions"; exit 1; }
else
  echo "ROAM_VERSION must be a release number such as $bundled, or \"latest\". It is \"$wanted\"."
  exit 1
fi
echo "$version" > /run/roam-version
gosu pi mkdir -p "$versions"
echo "$version" > "$versions/last"
# Keep only the release in use.
find "$versions" -mindepth 1 -maxdepth 1 -type d ! -name "$version" -exec rm -rf {} +

echo "Starting Pi Roam $version..."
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
