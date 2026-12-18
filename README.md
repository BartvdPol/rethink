# Rethink for Home Assistant OS

Run a local replacement for the LG ThinQ cloud and expose compatible ThinQ2 appliances to Home Assistant through MQTT Discovery. This community-maintained app is a fork of [oirad/hassio-rethink](https://github.com/oirad/hassio-rethink) and uses the [Rethink server by anszom](https://github.com/anszom/rethink). It is not affiliated with LG or Home Assistant.

## Install

[![Add repository to Home Assistant](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2FBartvdPol%2Frethink)

Alternatively, add `https://github.com/BartvdPol/rethink` in **Settings → Apps → App Store → Repositories**, then install **Rethink – LG ThinQ Local Server**.

Requirements: Home Assistant OS with Supervisor (amd64 or aarch64), a reachable authenticated MQTT broker used by Home Assistant, local DNS overrides, and a compatible ThinQ2 appliance. The app builds locally and needs internet access during installation; the appliance can operate locally after provisioning.

**Read the [installation and pairing guide](rethink/DOCS.md) before starting.** Reprovisioning redirects the appliance away from the original LG cloud.

## Compatibility

Tested with LG P12SND (RAC_056905_WW, device type 401, firmware 55702, ThinQ2 4.9). Local HTTPS on TCP 443 and MQTT over TLS on TCP 8885, automatic reconnection and 31 Home Assistant entities were verified on this installation. Active Energy Control settings of 80%, 60% and 40% were confirmed by device feedback; actual electrical power limits under cooling load have not been measured.

Other models and firmware may behave differently. This app intentionally does not expose ThinQ1 endpoints or enable cloud bridging. Some ThinQ2 devices may require different ports. See the upstream project for broader protocol support.

## Why this fork?

- Explicit MQTT broker configuration, including external brokers.
- Isolated container networking and management through Home Assistant Ingress.
- Pinned upstream v0.1.6 commit and Node.js 24 image, with a reproducible npm lockfile.
- Local patches for dependency security and CA key usage/certificate validity.
- Persistent CA and MQTT configuration across app updates.

## Maintenance

The build pins upstream commit `e1ebe57ee8e66b4444800fa752e3192f5832b930` and a multiarchitecture Node image digest. Alpine packages are resolved from that image's package repositories. When updating, review upstream releases, driver and MQTT identity changes, local patches and the base image. Remove patches once equivalent fixes are upstream. Build and run upstream tests, dependency audit, strict TLS checks and provisioning regression tests before releasing. Back up app data before upgrading; verify the existing CA fingerprint, MQTT connection and device discovery afterwards.

The app retains its own Supervisor identity and data paths. Do not assume another Rethink app can import its data automatically. Review CA paths, broker options, ports and cloud bridge settings before migrating.

For issues, include the app version, appliance model, firmware, protocol version and redacted error messages. Never publish Wi-Fi credentials, MQTT passwords, private keys or unredacted device identifiers.

GPL-2.0. See [LICENSE](LICENSE).
