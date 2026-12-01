#!/bin/bash
# Flash an OpenWrt initramfs image through the ipTIME stock firmware updater
# (the same /cgi/service.cgi + /cgi/firmware.cgi calls the stock web UI makes).
# Tested on stock firmware 16.00.8.
# Usage: scripts/flash-stock.sh <router-ip> <admin-id> <initramfs.bin>
#        (the admin password is asked interactively)
set -euo pipefail
IP="$1"; ID="$2"; IMG="$3"
read -r -s -p "admin password for $ID@$IP: " PW; echo
JAR="$(mktemp)"; trap 'rm -f "$JAR"' EXIT
svc() { curl -s -m 15 -b "$JAR" -c "$JAR" -H 'Content-Type: application/json; charset=utf-8' \
          -H "Referer: http://$IP/ui/" -X POST --data-binary "$1" "http://$IP/cgi/service.cgi"; echo; }

login=$(python3 -c 'import json,sys; print(json.dumps({"method":"session/login","params":{"id":sys.argv[1],"pw":sys.argv[2]}}))' "$ID" "$PW")
svc "$login" | grep -q '"done"' || { echo "login failed"; exit 1; }
svc '{"method":"firmware/info"}'
svc '{"method":"firmware/upgrade/prepare","params":{"method":"manual"}}'
curl -s -m 180 -b "$JAR" -c "$JAR" -H "Referer: http://$IP/ui/" \
     -F "file=@$IMG;filename=upgrade;type=application/octet-stream" \
     -w 'upload: http %{http_code}, %{size_upload} bytes\n' -o /dev/null "http://$IP/cgi/firmware.cgi"
for _ in $(seq 1 20); do svc '{"method":"firmware/upgrade/status"}' || true; sleep 3; done
echo "The router writes the image and reboots into OpenWrt (192.168.1.1) in about 2 minutes."
