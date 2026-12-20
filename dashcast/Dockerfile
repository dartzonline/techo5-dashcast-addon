# Home Assistant add-on wrapper for TECHO5 dashcast.
#
# Starts from the upstream pre-built image (Go program + headless Chromium),
# adds jq so our run.sh can read /data/options.json (the HA add-on options),
# and swaps the entrypoint to run.sh. run.sh exports the HA_* and DASHCAST_*
# environment variables upstream dashcast expects, then execs it.
FROM ghcr.io/huskerminion/techo5-dashcast:latest

# chromedp/headless-shell is Debian-based; jq is the lightweight way to
# read a single key out of /data/options.json. We only need it at runtime.
USER root
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends jq; \
    rm -rf /var/lib/apt/lists/*

COPY run.sh /run.sh
RUN chmod 0755 /run.sh

# Stay root at start: Home Assistant makes /data/options.json readable by root only.
# run.sh reads it, then drops to the upstream's unprivileged user (65534) with setpriv
# before starting dashcast, so Chrome and the page code still never run as root.
ENV HOME=/tmp
ENV LISTEN=:9555
EXPOSE 9555

ENTRYPOINT ["/run.sh"]
