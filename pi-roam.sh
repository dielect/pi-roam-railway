#!/bin/bash
# Runs the Pi Roam that ROAM_VERSION chose: the tested build in this image, or the latest one kept on the volume.
latest=/data/.roam-latest/pi/install/current/bin/pi-roam
if [ "${ROAM_VERSION:-tested}" = latest ] && [ -x "$latest" ]; then exec "$latest" "$@"; fi
exec /opt/roam/pi/install/current/bin/pi-roam "$@"
