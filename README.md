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

### Access granted by the mounts and devices:

- `--security-opt label=disable`: Disables SELinux label separation for this container. This can let it access mounted files that SELinux would otherwise block
- `--userns=keep-id`: Maps your host user—and, by default, your group—to the same numeric IDs inside the container. This helps the container access your files as your user rather than as host root
- `--group-add keep-groups`: Passes your supplementary host-group access through to the container. This can enable access to devices or files available only through those groups
- `-e DISPLAY="$DISPLAY"`: Passes the host’s display address into the container so the GUI can connect to it
- `-e SDL_VIDEODRIVER=x11`: Tells SDL to use X11 for video. No host permission by itself.
- `-e SDL_AUDIODRIVER=alsa`: Tells SDL to use ALSA for audio. No host permission by itself.
- `-e HOME=/home/q3rally`: Sets the container’s home-directory environment variable. The bind mount below makes that path use your host config directory.
- `-v /tmp/.X11-unix:/tmp/.X11-unix`: Exposes the host’s X11 display socket(s). GUI access can allow the app to interact with your graphical session
- `-v "$HOME/.asoundrc":/etc/asound.conf:ro`: Mounts ALSA configuration file
- `-v "$HOME/q3rally-config":/home/q3rally`: Mounts that host directory at the container’s home path. Since there’s no :ro, it is read-write: the container can change or delete files in that directory
- `-v /dev/input:/dev/input`: Exposes input-device files to the container
- `-v /run/udev:/run/udev:ro`: Exposes udev device metadata
- `--device /dev/dri`: Makes the host’s graphics devices available inside the container
- `--device /dev/snd`: Makes the host’s sound devices available inside the container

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

## License

Q3Rally is licensed under the GNU General Public License version 2
([COPYING](COPYING)).

* The source code in `engine/` is licensed under the GPLv2 or later unless
  specified otherwise ([engine/docs/COPYING.txt](engine/docs/COPYING.txt)).
* The launcher (`launcher/`), the Ladder service (`ladder_service/`), the
  tools (`tools/`), the tests and the release scripts are licensed under the
  GPLv2 or later as well.
* The game data in `baseq3r/` is licensed under the GPLv2
  ([baseq3r/documents/license.txt](baseq3r/documents/license.txt)). Some
  third-party parts of it are "version 2 only", so the data stays at version 2.
* Third-party authors and their licenses are listed in
  [baseq3r/documents/credits.txt](baseq3r/documents/credits.txt).
* The license status of every file is tracked in
  [docs/assets/lizenz_einheiten.csv](docs/assets/lizenz_einheiten.csv)
  (see [docs/assets/README.md](docs/assets/README.md)).
