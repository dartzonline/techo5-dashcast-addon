# Changelog

## 1.0.1

- Fix: `jq: Could not open file /data/options.json: Permission denied`. The container now starts
  as root to read the add-on options, then drops to uid 65534 with `setpriv` before starting
  dashcast.

## 1.0.0 — initial release

- Wraps the upstream `ghcr.io/huskerminion/techo5-dashcast:latest` image.
- Reads HA add-on options from `/data/options.json`: `ha_url`, `ha_token`, `dashcast_key`,
  `warm_for`, `warm_count`, `pages`.
- Exposes port 9555/tcp for Echo Show devices on the LAN to connect to.
- Runs as the upstream's non-root user (uid 65534).
