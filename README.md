# Unofficial q3rally docker image

Personal image for [q3rally](https://github.com/Q3Rally-Team/q3rally), published for that community. Written with help from [Grok](https://grok.com).

The image is `ghcr.io/danrobi11/q3rally:latest`.

The engine is GPL-2.0-or-later. The `baseq3r` data has no known free license and upstream treats it as non-commercial. This image downloads the official Linux archive at build time, on Fedora rawhide, with Fedora Mesa, ALSA, and sdl2-compat.

Credit to [Q3Rally-Team/q3rally](https://github.com/Q3Rally-Team/q3rally).

## How to

Create the config directory first. Podman does not create a missing bind source.

```
mkdir -p "$HOME/q3rally-config"
```

```
podman pull ghcr.io/danrobi11/q3rally:latest

podman run -d --rm --name q3rally \
  --security-opt label=disable \
  --userns=keep-id \
  --group-add keep-groups \
  -e DISPLAY="$DISPLAY" \
  -e SDL_VIDEODRIVER=x11 \
  -e SDL_AUDIODRIVER=alsa \
  -e HOME=/home/q3rally \
  -v /tmp/.X11-unix:/tmp/.X11-unix \
  -v "$HOME/.asoundrc":/etc/asound.conf:ro \
  -v "$HOME/q3rally-config":/home/q3rally \
  -v /dev/input:/dev/input \
  -v /run/udev:/run/udev:ro \
  --device /dev/dri \
  --device /dev/snd \
  ghcr.io/danrobi11/q3rally:latest
```

`HOME` is that mount, so settings stay on the host under `~/q3rally-config/.q3rally`. OpenAL uses the mounted `~/.asoundrc` through `/etc/asound.conf`. `/dev/input` and `/run/udev` are there so SDL can see a gamepad.

### X11

Add this to the end of `~/.bashrc` (or ~/.bash_profile):

```
# Allow local X11 access for containers
if [ -n "$DISPLAY" ]; then
  xhost +SI:localuser:$(id -un) >/dev/null 2>&1
fi
```

On a desktop environment, put `xhost-local.desktop` in `~/.config/autostart/`:

```
[Desktop Entry]
Type=Application
Name=Xhost Local
Exec=xhost +SI:localuser:%u
X-GNOME-Autostart-enabled=true
```
