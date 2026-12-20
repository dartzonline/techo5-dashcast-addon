#!/bin/bash
# Read Home Assistant add-on options from /data/options.json, export them
# in the form upstream dashcast expects, then hand off to the dashcast binary.
# Nothing is logged that holds HA_TOKEN or DASHCAST_KEY.
set -euo pipefail

OPTIONS=/data/options.json
if [[ ! -f "$OPTIONS" ]]; then
    echo "run.sh: $OPTIONS not found; is this running as a Home Assistant add-on?" >&2
    exit 1
fi

# Required options. jq -e returns non-zero if the key is missing or null; the
# empty-string default in config.yaml means "unset", which we treat as error.
ha_url=$(jq -r '.ha_url // empty' "$OPTIONS")
ha_token=$(jq -r '.ha_token // empty' "$OPTIONS")
dashcast_key=$(jq -r '.dashcast_key // empty' "$OPTIONS")

if [[ -z "$ha_url" ]]; then
    echo "run.sh: 'ha_url' is empty; set it on the add-on's Configuration tab." >&2
    exit 1
fi
if [[ -z "$ha_token" ]]; then
    echo "run.sh: 'ha_token' is empty; set it on the add-on's Configuration tab." >&2
    echo "  Create a long-lived access token for a non-administrator Home Assistant user." >&2
    exit 1
fi
if [[ -z "$dashcast_key" ]]; then
    echo "run.sh: 'dashcast_key' is empty; set it on the add-on's Configuration tab." >&2
    echo "  Any long random string; 'openssl rand -base64 24' is one way." >&2
    exit 1
fi

export HA_URL="$ha_url"
export HA_TOKEN="$ha_token"
export DASHCAST_KEY="$dashcast_key"

# Optional tuning.
warm_for=$(jq -r '.warm_for // empty' "$OPTIONS")
warm_count=$(jq -r '.warm_count // empty' "$OPTIONS")
pages=$(jq -r '.pages // empty' "$OPTIONS")

if [[ -n "$warm_for" ]]; then
    export DASHCAST_WARM_FOR="$warm_for"
fi
if [[ -n "$warm_count" ]]; then
    export DASHCAST_WARM_COUNT="$warm_count"
fi
if [[ -n "$pages" ]]; then
    export DASHCAST_PAGES="$pages"
fi

echo "dashcast starting: HA_URL=$HA_URL LISTEN=${LISTEN:-:9555}"
exec setpriv --reuid=65534 --regid=65534 --clear-groups /usr/local/bin/dashcast
