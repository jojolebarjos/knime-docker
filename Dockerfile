# syntax=docker/dockerfile:1

FROM scratch AS downloads
ADD --chmod=644 --checksum=sha256:8bd577cce6e3f418166fb667789e2b03920c581ec9050a4d1ab48c7ac413ed71 \
    https://github.com/selkies-project/selkies/releases/download/2.3.2/selkies-2.3.2-amd64.deb /selkies.deb
ADD --chmod=644 --checksum=sha256:995811d01e307e43e0e8a06fb366056e5ef708f3a99223249d8423b93d5d3288 \
    https://download.knime.org/analytics-platform/linux/knime_5.5.2.linux.gtk.x86_64.tar.gz /knime.tar.gz

FROM ubuntu:22.04

# Selkies bundles its own X server, sound server and desktop.
# The other packages are what KNIME and its embedded Chromium need, a terminal,
# and xrdb (x11-xserver-utils), which Selkies uses to scale the desktop on HiDPI screens.
RUN --mount=from=downloads,target=/downloads \
    apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install --no-install-recommends -y \
        ca-certificates \
        fonts-dejavu-core \
        libasound2 \
        libdbus-glib-1-2 \
        libegl1 \
        libgbm1 \
        libgtk-3-0 \
        libnss3 \
        libxtst6 \
        x11-xserver-utils \
        xfce4-terminal \
        /downloads/selkies.deb \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home --uid 1000 --shell /bin/bash knime \
    && install --directory --owner=knime --group=knime /opt/knime

USER knime
WORKDIR /home/knime

# KNIME ships with a fixed 2 GB heap; follow the container's memory limit instead.
RUN --mount=from=downloads,target=/downloads \
    tar -xzf /downloads/knime.tar.gz -C /opt/knime --strip-components=1 \
    && sed -i 's/^-Xmx.*/-XX:MaxRAMPercentage=50/' /opt/knime/knime.ini \
    && grep -q '^-XX:MaxRAMPercentage=50$' /opt/knime/knime.ini

COPY knime.desktop /usr/share/applications/

# Plain HTTP, as TLS is terminated by the reverse proxy (or not needed on localhost).
# KNIME 5.5 does not support Wayland, and its interface ignores HiDPI scaling, so let the
# browser enlarge the desktop instead (can be changed in the Selkies menu).
ENV LANG=C.UTF-8 \
    SELKIES_PUBLIC=true \
    SELKIES_PORT=8080 \
    SELKIES_ENABLE_HTTPS=false \
    SELKIES_WAYLAND=false \
    SELKIES_USE_CSS_SCALING=true \
    SELKIES_QUARANTINE_XDG=off \
    SELKIES_BASIC_AUTH_USER=knime

EXPOSE 8080

CMD ["selkies"]
