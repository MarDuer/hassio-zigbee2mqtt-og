# Zigbee2MQTT_OG for Home Assistant

Home Assistant installs an app only once per repository. This unofficial
repository provides the
[official Zigbee2MQTT app](https://github.com/zigbee2mqtt/hassio-zigbee2mqtt)
under a second name, so that a second coordinator can run next to the first.

The official images are used unmodified. Only the values in
[`scripts/overrides.jq`](scripts/overrides.jq) differ:

| Setting | Value |
|---|---|
| Name | `Zigbee2MQTT_OG` |
| Data path | `/config/zigbee2mqtt_og` |
| MQTT base topic | `zigbee2mqtt_og` |
| Socat host port | `8486` |

## Installation

1. In Home Assistant open the app store, then **⋮ → Repositories**, and add
   `https://github.com/MarDuer/hassio-zigbee2mqtt-og`.
2. Install **Zigbee2MQTT_OG**, but do not start it yet.
3. Enter the coordinator under `serial` in the app configuration. Example for a
   network coordinator with a Texas Instruments chip:

   ```yaml
   port: tcp://192.0.2.10:6638
   baudrate: 115200
   adapter: zstack
   ```

4. Start the app. Use a different Zigbee channel than the first instance, and
   let it generate its own PAN ID, extended PAN ID and network key.

Never point two instances at the same coordinator or the same data path.

## Updates

A [GitHub Action](.github/workflows/sync.yml) checks once a day for a new
official release. It waits until the images are available, applies the
overrides and commits the result. Home Assistant then offers the update.

The run fails on purpose if the official app description changes in a way the
overrides do not expect. To run it by hand: **Actions → Sync with upstream →
Run workflow**, or locally `./scripts/sync.sh`.

## License

Apache License 2.0, like the official app. `CHANGELOG.md`, `DOCS.md`, the icons
and `config.json` in `zigbee2mqtt_og/` come from the official repository;
`config.json` is modified as described above.
