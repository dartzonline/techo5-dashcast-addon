# TECHO5 Dashcast — Home Assistant add-on repository

A Home Assistant add-on repository containing [Dashcast](./dashcast/) — a wrapper around the
[upstream TECHO5 `dashcast`](https://github.com/HuskerMinion/techo5/tree/main/dashcast) service that
streams HA dashboards (and chosen web pages) to TECHO5 Echo Show devices.

## Add this repository to Home Assistant

1. In Home Assistant, go to **Settings → Add-ons → Add-on Store**.
2. Click the three-dot menu (top right) → **Repositories**.
3. Paste this repo's URL (the one shown in your browser's address bar for this GitHub repo) and
   click **Add**.
4. Close the dialog and reload the store. **Dashcast** will appear in the list.
5. Click it → **Install** → **Configuration** tab → fill in the required options → **Start**.

Full install and configuration docs: [`dashcast/README.md`](./dashcast/README.md).

## What's in this repo

```
.
├── repository.yaml          # add-on repository metadata (shown in HA's Repositories dialog)
├── README.md                # this file
└── dashcast/                # the add-on itself
    ├── config.yaml          # add-on metadata and options schema (what HA reads)
    ├── Dockerfile           # wraps upstream dashcast image, swaps in run.sh entrypoint
    ├── run.sh               # reads /data/options.json, exports env vars, execs dashcast
    ├── README.md            # user-facing docs rendered on the add-on page
    └── CHANGELOG.md
```

## Making this your own

Before pushing this to GitHub as a custom add-on repo:

1. Open `repository.yaml` and fill in `url:` with your GitHub repo URL and `maintainer:` with your
   name/email (or leave as placeholders — HA doesn't strictly require real values here, but they
   show up in the Repositories dialog).
2. `git init && git add . && git commit -m 'initial dashcast add-on'` and push to a public (or
   private, if you grant HA an auth token) GitHub repo.
3. In Home Assistant, add your GitHub repo URL via **Add-on Store → Repositories**.

## Why a wrapper and not just `image:`

Home Assistant add-ons pass their configuration through `/data/options.json`, but upstream
dashcast reads its config from environment variables (`HA_URL`, `HA_TOKEN`, `DASHCAST_KEY`, …).
The wrapper layer in this repo:

1. Builds a thin image on top of `ghcr.io/huskerminion/techo5-dashcast:latest`.
2. Reads the HA add-on options at container start via `jq`.
3. Exports them as environment variables, then `exec`s the upstream dashcast binary.

No changes to upstream dashcast — if a new upstream release comes out, bump the `FROM` line in
`dashcast/Dockerfile` (or just rely on `:latest` and re-build the add-on).
