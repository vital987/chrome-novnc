FROM alpine:3.19.1

LABEL AboutImage "Alpine_Chromium_NoVNC"
LABEL Maintainer "Apurv Vyavahare <apurvvyavahare@gmail.com>"

# VNC Server Password
ENV VNC_PASS="CHANGE_IT" \
    # VNC Server Title(w/o spaces)
    VNC_TITLE="Chromium" \
    # VNC Resolution(720p is preferable)
    VNC_RESOLUTION="1280x720" \
    # VNC Shared Mode
    VNC_SHARED=false \
    # Local Display Server Port
    DISPLAY=:0 \
    # NoVNC Port
    NOVNC_PORT=$PORT \
    PORT=8080 \
    # Heroku No-Sleep Mode
    NO_SLEEP=false \
    # Locale
    LANG=en_US.UTF-8 \
    LANGUAGE=en_US.UTF-8 \
    LC_ALL=C.UTF-8 \
    TZ="Asia/Kolkata" \
    # PULSE SERVER
    PULSE_SERVER=unix:/run/pulse/native \
    PULSE_COOKIE=/tmp/pulse-cookie

# Copy assets
COPY assets/ /

# Install necessary packages including PulseAudio
RUN apk update && \
    apk add --no-cache \
    pulseaudio pulseaudio-utils pulseaudio-alsa \
    tzdata ca-certificates supervisor curl wget openssl bash python3 py3-requests sed unzip xvfb x11vnc websockify openbox chromium nss alsa-lib font-noto font-noto-cjk

# Generate SSL certificate for noVNC
RUN openssl req -new -newkey rsa:4096 -days 36500 -nodes -x509 \
    -subj "/C=IN/O=Dis/CN=www.google.com" \
    -keyout /etc/ssl/novnc.key -out /etc/ssl/novnc.cert > /dev/null 2>&1

# Configure TimeZone
RUN cp /usr/share/zoneinfo/$TZ /etc/localtime && \
    echo $TZ > /etc/timezone

# Create necessary PulseAudio directories
RUN mkdir -p /run/pulse /root/.config/pulse

# Clean up unnecessary files to reduce image size
RUN apk del build-base curl wget unzip tzdata openssl && \
    rm -rf /var/cache/apk/* /tmp/*

# Set up Supervisor to manage services (VNC, PulseAudio, etc.)
ENTRYPOINT ["supervisord", "-l", "/var/log/supervisord.log", "-c"]

# Supervisor configuration file (adjust this as needed)
CMD ["/config/supervisord.conf"]
