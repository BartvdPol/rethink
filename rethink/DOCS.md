# Installation and local pairing

## Requirements and limitations

- Home Assistant OS with Supervisor, on amd64 or aarch64.
- An authenticated MQTT broker reachable by both Home Assistant and this app, with MQTT Discovery enabled in Home Assistant.
- Control over local DNS and the appliance's network access.
- A Wi-Fi-capable computer for provisioning.
- A compatible ThinQ2 appliance. LG P12SND (RAC_056905_WW, type 401, firmware 55702, protocol 4.9) is verified; other models are not guaranteed.

This app replaces the appliance's LG cloud connection. Existing ThinQ cloud functionality may stop working. ThinQ1 endpoints and cloud bridging are intentionally disabled. Keep a record of your original network settings.

## Install and configure

1. Add `https://github.com/BartvdPol/rethink` to the Home Assistant App Store repositories and install **Rethink – LG ThinQ Local Server**.
2. Configure the app options before starting it:

   | Option | Example | Purpose |
   | --- | --- | --- |
   | hostname | rethink.lgthinq.com | Advertised local server hostname; keep the default for this guide |
   | mqtt_host | core-mosquitto | HA Mosquitto app hostname, or your external broker's address |
   | mqtt_port | 1883 | Broker TCP port |
   | mqtt_user | rethink | Dedicated authenticated broker account |
   | mqtt_password | your own password | Required broker password |

   Use the same broker as Home Assistant. The launcher uses plain MQTT (not MQTTS) for this broker connection, so keep it on a trusted network. Create the broker account before starting. The LG-to-Rethink MQTT connection is separate and uses TLS.
3. Configure your local DNS resolver (Pi-hole, AdGuard Home or equivalent):

   | DNS name | A record |
   | --- | --- |
   | common.lgthinq.com | Your Home Assistant host's LAN IPv4 address |
   | rethink.lgthinq.com | Your Home Assistant host's LAN IPv4 address |

   Use your own address, not the container IP. Ensure the appliance uses this resolver and does not receive public AAAA answers for these names. Overrides may affect other LG devices using the same resolver; scope them where possible.
4. Ensure TCP 443 and 8885 are free on the HA host and reachable from the appliance's network. Keep the default mappings because the server advertises port 8885. The management port 44401 stays internal and is accessed through Ingress. Do not forward these ports from the internet.
5. Start Rethink and enable **Start on boot** and **Watchdog**. Open the app's web UI and check the log for `HA mqtt connection established`.
6. Block appliance WAN access while allowing local DNS and access to Rethink. Do not block the local provisioning connection.

## Pair an appliance

Prepare the [upstream provisioning tool](https://github.com/anszom/rethink/blob/e1ebe57ee8e66b4444800fa752e3192f5832b930/rethink-setup.ts) on your computer while internet access is available. The following commands are for a POSIX shell with Git, Node.js 24 and npm:

```sh
git clone https://github.com/anszom/rethink.git
cd rethink
git checkout --detach e1ebe57ee8e66b4444800fa752e3192f5832b930
npm ci --ignore-scripts
```

1. Put the appliance into Wi-Fi pairing mode according to its manual. On the tested P12SND.NS0 with AKB76044811 remote, holding Power for approximately three seconds worked ([LG product sheet](https://cms.intermetal.bg/storage/uploads/2025/03/14/67d3e6ab00090RAC---P12SND---PDB.pdf#page=33)).
2. Connect your computer to the temporary LG Wi-Fi network. No internet access on this network is expected. Find its IPv4 gateway (often 192.168.120.254).
3. From the prepared repository, run the following for a WPA2/AES network. Substitute your actual gateway and SSID:

```bash
read -r -s -p 'Wi-Fi password: ' WIFI_PASSWORD
printf '\n'
./node_modules/.bin/tsx rethink-setup.ts --security WPA2_PSK 192.168.120.254 'YOUR_IOT_SSID' "$WIFI_PASSWORD"
unset WIFI_PASSWORD
```

   The upstream CLI takes the password as a process argument and may print device details. The prompt avoids recording the literal password in shell history, but does not hide it from local process inspection. Use a trusted computer and do not share raw output. The tool uses relaxed TLS verification for the temporary appliance setup connection; this is not a recommendation to disable verification on the normal Rethink server. On Windows, run from a native Node environment if WSL cannot route to the appliance. The maintainer's separately tested offline launcher is not currently distributed in this repository.
4. After `releaseDev` succeeds, reconnect the computer to its normal network. Check that the appliance appears in Rethink and Home Assistant. Successful provisioning alone does not prove a successful device MQTT session.

## Troubleshooting

| Symptom | Check |
| --- | --- |
| App fails to start | MQTT options, app logs, host port conflicts on 443/8885 |
| No setup response | Temporary Wi-Fi, gateway, TCP 5500, computer routing |
| Setup succeeds but no device appears | DHCP, DNS overrides, LAN firewall, TCP 443/8885 |
| TLS alert unknown_ca | CA offered during provisioning, trusted CA on device, server chain and certificate extensions |
| Device appears but no HA entities | Shared broker, authentication, Discovery, app logs |

Some firmware may require port 8883 instead of the advertised 8885. This configuration has only been verified with 8885. Do not disable certificate validation, factory-reset the appliance or remove a working broker merely to troubleshoot.

## Certificates, backups and updates

The app generates a local RSA-4096 CA with SHA-256, critical CA basic constraints and key usage (keyCertSign and cRLSign), SKI and AKI. Server certificates use RSA-2048, DNS SAN and serverAuth. Issued certificates are capped at the CA expiry. Existing CA files are preserved, not silently replaced; older installations may need a deliberate CA migration and reprovisioning if their device rejects the old CA.

Back up the app and Home Assistant before updating. Keep backups private because they contain keys and MQTT credentials. The app persists `/data/ca.cert`, `/data/ca.key` and `/data/options.json`; `/data/config.json` is regenerated from options. Keep the repository identity, app slug, MQTT prefixes and appliance ID stable. Home Assistant maintains its own entity registry.

After updating, verify the CA fingerprint, broker connection, device availability and existing Discovery entities. If necessary restore the previous compatible app version and matching persistent data. Use the CA already trusted by the appliance. Do not replace it routinely.

There is no automatic certificate-expiry alert in this app. Check CA and server certificate expiry during maintenance and plan renewal before expiry. The Supervisor watchdog monitors the management endpoint, not certificate validity.

## Verified LG P12SND functionality

The tested appliance created 31 enabled entities and reconnected automatically after a Rethink restart. In cooling mode, device feedback and Home Assistant confirmed Active Energy Control settings of off, 80%, 60% and 40%. Off removes the limit. Actual electrical power reduction under cooling load remains unmeasured.

The following inventory is from that installation; entity IDs and supported functions vary by device. Suffixes are shown for the example prefix `lg_air_conditioner`.

| Domain | Entities | Comparison with ProtoART |
| --- | --- | --- |
| climate | lg_air_conditioner | Overlap: power, mode, setpoint, fan, swing |
| button | reset_filter_usage | Additional filter management |
| number | sleep_timer, turn_off_timer, turn_on_timer | Additional device timers |
| select | active_energy_control, auto_dry_fan | Additional settings |
| sensor | auto_dry_remaining, capacity_nominal, eev_opening, fan_rpm, filter_life_time, filter_usage_last_reset, filter_used_time, odu_air_temperature, odu_hex_temperature, pipe_gas_temperature, pipe_liquid_temperature, power | Additional LG measurements; measurement points may differ |
| sensor | error_code, humidity | Overlap |
| switch | auto_dry | Overlap |
| switch | ai_air, beep, goodsleep, goodsleep_adjusts_operation, goodsleep_adjusts_temperature, jet_cool, low_heating, soft_air, window_detection | Additional functions; some are mode-dependent |

ProtoART is optional. If already installed, it can remain the primary control path while Rethink supplies additional functions. Avoid conflicting automations, especially between binary energy saving and percentage-based Active Energy Control. Simultaneous conflicting commands were not tested. See the [ProtoART MQTT reference](https://protoart.net/knowledgebase/lg_cnremo_ata_wifi_http_api_mqtt_topics/).
