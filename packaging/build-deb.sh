#!/usr/bin/env bash
# Builds the screen-lock-button .deb package. Requires fpm (brew/gem install fpm).
set -euo pipefail

VERSION="${1:-1.0.0}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIST="$ROOT/dist"

mkdir -p "$DIST"

fpm -s dir -t deb \
  -n screen-lock-button \
  -v "$VERSION" \
  --license MIT \
  --description "LAN screen-lock button for parental screen-time enforcement" \
  --url "https://github.com/rreinhardt9/screen-lock-button" \
  --maintainer "Ross Reinhardt" \
  --architecture all \
  --depends python3 \
  --depends python3-flask \
  --deb-systemd "$ROOT/screen-lock-button.service" \
  --deb-systemd-enable \
  --deb-systemd-auto-start \
  -p "$DIST/:name_:version_:architecture.:type" \
  -C "$ROOT" \
  app.py=/opt/screen-lock-button/app.py \
  templates=/opt/screen-lock-button/templates \
  static=/opt/screen-lock-button/static

echo "Built: $DIST/screen-lock-button_${VERSION}_all.deb"
