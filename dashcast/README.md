# Dashcast (Home Assistant add-on)

Stream Home Assistant dashboards — and chosen web pages — to [TECHO5](https://github.com/HuskerMinion/techo5)
Echo Show devices, exactly as Home Assistant draws them (custom cards and themes included).

This is a Home Assistant add-on wrapper around the upstream
[`dashcast`](https://github.com/HuskerMinion/techo5/tree/main/dashcast) service. It runs a headless
Chromium in the add-on container, opens each dashboard at the Echo's screen size, and streams only
changed regions to the device over an encrypted link. Touches on the Echo are sent back and replayed
on the page.

## When to use this vs. the upstream Docker Compose setup

Use this add-on if you want dashcast to live inside your Home Assistant install, managed through the
HA UI — starts/stops/updates with HA, options in the HA UI, logs in the HA UI.

Use the upstream [Docker Compose setup](https://github.com/HuskerMinion/techo5/tree/main/dashcast)
if you want to run dashcast on a separate machine (NAS, Pi, cloud VM) or run multiple instances for
different Home Assistant users.

## Install

1. In Home Assistant, go to **Settings → Add-ons → Add-on Store → ⋮ (top right) → Repositories**.
2. Paste this repository's URL and click **Add**.
3. Reload the add-on store. **Dashcast** will appear in the list.
4. Click it, then **Install**. The first install builds the image (a few minutes on a Pi).

## Set it up

### Prerequisites

1. **A dedicated Home Assistant user, not an administrator.** In HA, go to
   **Settings → People → Users → Add user**. Give it a name like `dashcast` and uncheck
   **Administrator**. Sign in to HA as that user once (incognito window works), then go to
   their profile → **Security** → **Long-lived access tokens** → **Create token**.
2. **A random shared key** that each Echo Show will present. At least 16 characters;
   `openssl rand -base64 24` is one way.

### Add-on options

Open the add-on's **Configuration** tab and fill in:

| Option         | Required | What it is                                                             |
| -------------- | -------- | ---------------------------------------------------------------------- |
| `ha_url`       | yes      | Home Assistant URL as reachable from the add-on. The default `http://homeassistant:8123` works on HA OS / HA Supervised. |
| `ha_token`     | yes      | The long-lived access token from the step above.                       |
| `dashcast_key` | yes      | The random shared key. ≥ 16 chars.                                     |
| `warm_for`     | no       | How long a dashboard stays ready after a screen goes idle. Default `5m`. Use `12h` for Echos that sleep a long time between uses. |
| `warm_count`   | no       | How many warmed dashboards to keep at once (1–16). Default `4`. Each one holds ~150–250 MB in the add-on container. |
| `pages`        | no       | Extra web pages a device may show besides HA dashboards. See **Web pages** below. |

Click **Save**, then **Start** on the Info tab.

### Point an Echo at the add-on

On each TECHO5 device:

1. Open its setup page (press and hold the three top buttons for 5 seconds, or
   `http://<device-ip>:8181/setup`).
2. **Screen** tab → **Dashboard server** → enter `http://<home-assistant-host>:9555` and the
   `dashcast_key` you set above. (Hostname is your HA host's LAN address or hostname; the port 9555
   is what this add-on exposes.)
3. In HA: **Settings → Devices & services → Devices →** the device → **Configuration** card.
   Set **Dashboard** to **Streamed** and pick one in **Dashboard to show**.
4. Optionally turn on **Dashboard when idle** so it shows the dashboard in place of the clock.

Swipe in from the left edge of the Echo's clock to open the dashboard.

## Web pages

To show arbitrary web pages besides HA dashboards, fill the `pages` option like:

```
Status=https://status.example.lan/board,
Art=https://art.example.com/today|refresh=30m,
Photos=https://photos.example.com/slideshow|refresh=10m
```

Each entry is `name=URL`, separated by commas or newlines. Append `|refresh=10m` (≥ 30s) to reload.
Write a literal comma in a URL as `%2C` and a literal `|` as `%7C`. The device offers each as
**Web: name** in **Dashboard to show**. Pages open in a browser context with no HA token or
cookies — dashcast deliberately keeps HA away from arbitrary pages.

See the upstream README section on **Web pages** for the full rules.

## Security

- `dashcast_key` and the `9555` port **stay on your LAN**. Do not forward port 9555 from your
  router. Anyone who can reach it and knows the key can see your dashboards.
- Use a **non-administrator HA user** for the token. dashcast refuses non-dashboard HA pages, and
  a non-admin user is a second wall against a device somehow steering to Settings or Add-ons.
- **Custom HA cards run with the token.** Install cards you trust.

Read the upstream [`dashcast` Security section](https://github.com/HuskerMinion/techo5/tree/main/dashcast#security)
before exposing this to shared or guest networks.

## Troubleshooting

- **Add-on starts then stops.** Check the add-on's **Log** tab. An empty `ha_token` or
  `dashcast_key` is the usual cause — the start-up script prints which option is missing.
- **Device shows "NOT LIVE" across the picture.** The Echo lost its connection to dashcast for
  ~15 seconds (network blip, dashcast restart). It reconnects automatically.
- **Memory usage grows.** Each active or warmed tab holds 150–250 MB. Lower `warm_count` or
  `warm_for` if the add-on's RAM footprint matters.
- **Verify the port is reachable.** On any device on the same network:
  `curl -v http://<home-assistant-host>:9555` should complete the TCP connect (dashcast rejects
  the HTTP request because it speaks a Noise handshake, not HTTP — but the TCP connect succeeding
  tells you the port is open).

## Credits

- Upstream dashcast and TECHO5: [HuskerMinion/techo5](https://github.com/HuskerMinion/techo5).
- This add-on wrapper is a thin shim around that project's published image.
