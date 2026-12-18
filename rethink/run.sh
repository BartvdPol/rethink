#!/bin/bash
set -eu
umask 077

OPTIONS=/data/options.json
CONFIG=/data/config.json
mkdir -p /data/state

if ! jq -e '(.mqtt_host | type == "string" and length > 0) and (.mqtt_port | type == "number" and . >= 1 and . <= 65535) and (.mqtt_user | type == "string" and length > 0) and (.mqtt_password | type == "string" and length > 0)' "$OPTIONS" >/dev/null; then
    echo "[rethink] Configure MQTT host, port, username and password first." >&2
    exit 1
fi

jq '{
  hostname,
  homeassistant: {
    mqtt_url: ("mqtt://" + (.mqtt_user | @uri) + ":" + (.mqtt_password | @uri) + "@" + .mqtt_host + ":" + (.mqtt_port | tostring)),
    discovery_prefix: "homeassistant",
    rethink_prefix: "rethink",
    mqtt_user: "",
    mqtt_pass: ""
  },
  ca_key_file: "/data/ca.key",
  ca_cert_file: "/data/ca.cert",
  https_port: 443,
  mqtts_port: 8885,
  mqtt_port: 1885,
  thinq1_https_port: 46030,
  thinq1_port: 47878,
  management_port: 44401,
  bridge: {storage_path: "/data/state"},
  log: ["status"]
}' "$OPTIONS" > "$CONFIG.tmp"
chmod 600 "$CONFIG.tmp"
mv "$CONFIG.tmp" "$CONFIG"

echo "[rethink] Starting local server"
exec node /app/dist/rethink-cloud.js "$CONFIG"
