#!/usr/bin/env bash
# Downloads the free DB-IP Lite country and city databases (CC BY 4.0) into ./data.
# Run monthly, then restart the app so the new files are loaded:
#   scripts/update-geoip.sh && docker compose restart app
set -euo pipefail
# GNU date is assumed (Linux).
cd "$(dirname "$0")/.."
mkdir -p data
fetch() { # name, target
  for m in "$(date +%Y-%m)" "$(date -d '1 month ago' +%Y-%m)"; do
    if curl -fsSL "https://download.db-ip.com/free/dbip-$1-lite-$m.mmdb.gz" | gunzip > "data/$2.tmp" && [ -s "data/$2.tmp" ]; then
      mv "data/$2.tmp" "data/$2" && echo "updated data/$2 ($m)" && return 0
    fi
  done
  rm -f "data/$2.tmp"; echo "could not download $1 database" >&2; return 1
}
fetch country GeoLite2-Country.mmdb
fetch city GeoLite2-City.mmdb
