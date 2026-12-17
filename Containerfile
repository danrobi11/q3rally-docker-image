FROM fedora:rawhide

# Q3Rally v0.9.1 official Linux x86_64 archive.
# The archive ships lib/x86_64/libSDL2-2.0.so.0 and the client has an rpath
# to that directory. That copy is removed so the client loads Fedora
# sdl2-compat. Mesa and ALSA come from Fedora.

RUN dnf install -y --setopt=install_weak_deps=False \
    sdl2-compat \
    alsa-lib \
    alsa-utils \
    mesa-dri-drivers \
    mesa-libGL \
    libglvnd-glx \
    libX11 \
    libXext \
    libXcursor \
    libXi \
    libXrandr \
    libXinerama \
    libXxf86vm \
    openal-soft \
    libcurl \
    wget \
    unzip \
    && dnf clean all \
    && test -e /usr/lib64/libSDL2-2.0.so.0

RUN echo "downloading Q3Rally-v0.9.1-linux-x86_64.zip" \
    && stdbuf -oL -eL wget --progress=dot:mega --tries=5 --timeout=60 \
        -O /tmp/Q3Rally-v0.9.1-linux-x86_64.zip \
        https://github.com/Q3Rally-Team/q3rally/releases/download/v0.9.1/Q3Rally-v0.9.1-linux-x86_64.zip \
    && stdbuf -oL -eL wget --tries=5 --timeout=60 \
        -O /tmp/SHA256SUMS \
        https://github.com/Q3Rally-Team/q3rally/releases/download/v0.9.1/SHA256SUMS \
    && grep 'Q3Rally-v0.9.1-linux-x86_64.zip' /tmp/SHA256SUMS > /tmp/q3rally.sha256 \
    && test -s /tmp/q3rally.sha256 \
    && (cd /tmp && sha256sum -c q3rally.sha256) \
    && mkdir -p /tmp/q3r-src \
    && unzip -q /tmp/Q3Rally-v0.9.1-linux-x86_64.zip -d /tmp/q3r-src \
    && rm /tmp/Q3Rally-v0.9.1-linux-x86_64.zip /tmp/SHA256SUMS /tmp/q3rally.sha256 \
    && game=$(find /tmp/q3r-src -name q3rally.x86_64 -printf '%h\n' | head -n 1) \
    && test -n "$game" \
    && mkdir -p /opt/q3rally \
    && find "$game" -mindepth 1 -maxdepth 1 -exec mv {} /opt/q3rally/ \; \
    && rm -rf /tmp/q3r-src \
    && find /opt/q3rally -name 'libSDL2*.so*' -delete \
    && chmod +x /opt/q3rally/q3rally.x86_64 \
    && test -x /opt/q3rally/q3rally.x86_64 \
    && test -d /opt/q3rally/baseq3r

WORKDIR /opt/q3rally
ENTRYPOINT ["./q3rally.x86_64"]
