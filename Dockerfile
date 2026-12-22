FROM caddy:2 AS caddy

# Pi Roam ships glibc builds only, so no Alpine.
FROM debian:trixie-slim

LABEL org.opencontainers.image.source="https://github.com/dielect/pi-roam-railway" \
      org.opencontainers.image.description="Pi Roam, self-hosted on Railway or Docker (unofficial)" \
      org.opencontainers.image.licenses="MIT"

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      bash ca-certificates curl git gosu jq less openssh-client procps ripgrep tini unzip xz-utils \
 && rm -rf /var/lib/apt/lists/* \
 && useradd --uid 1000 --home-dir /data --no-create-home --shell /bin/bash pi

COPY --from=caddy /usr/bin/caddy /usr/local/bin/caddy

# The upstream installer checks every download against its manifest's SHA-256.
RUN curl -fsSL https://pi.dev/roam/install.sh -o /tmp/install.sh \
 && mkdir -p /opt/roam-home \
 && HOME=/opt/roam-home XDG_DATA_HOME=/opt/roam sh /tmp/install.sh --yes --no-enroll \
 && chmod -R a+rX /opt/roam /opt/roam-home \
 && rm /tmp/install.sh \
 && gosu pi /opt/roam/pi/install/current/bin/pi-roam --version

# Installed by device policy, so both must belong to root and be writable by nobody else.
COPY plugin/ /opt/roam-plugins/railway/
COPY pi.json /etc/pi/pi.json
COPY Caddyfile /etc/caddy/Caddyfile
COPY entrypoint.sh /usr/local/bin/entrypoint
COPY roam-link.sh /usr/local/bin/roam-link
COPY pi-roam.sh /usr/local/bin/pi-roam
RUN chmod -R u=rwX,go=rX /opt/roam-plugins /etc/pi /etc/caddy \
 && chmod 0755 /usr/local/bin/entrypoint /usr/local/bin/roam-link /usr/local/bin/pi-roam

ENV HOME=/data
WORKDIR /data
ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/entrypoint"]
