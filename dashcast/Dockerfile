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

# Match the upstream image's unprivileged user; see the note in its Dockerfile.
USER 65534:65534
ENV HOME=/tmp
ENV LISTEN=:9555
EXPOSE 9555

ENTRYPOINT ["/run.sh"]
