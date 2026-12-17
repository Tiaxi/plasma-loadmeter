# CPU and GPU Load

A compact KDE Plasma 6 panel widget that shows CPU and GPU usage together.
The blue and orange bars make sustained load easy to spot, even on a narrow
vertical panel. The readouts match [Net Meter](https://github.com/Tiaxi/plasma-netmeter).

![Panel readout and 60-second history popup with sample CPU and GPU readings](docs/screenshot.png)

Hover to see current usage, average usage, temperatures and GPU power draw.
Click to see the last minute of samples, with separate averages and peaks for
the CPU and GPU. Both charts use a fixed 0–100% scale.

## Install

Requires KDE Plasma 6 and its system monitor service (`ksystemstats`).

```sh
git clone https://github.com/Tiaxi/plasma-loadmeter.git
cd plasma-loadmeter
kpackagetool6 -t Plasma/Applet -i package
```

Right-click the panel, choose **Add Widgets…**, then search for **CPU and GPU Load**.

To update an existing installation, run these commands in the repository.

```sh
git pull --ff-only
kpackagetool6 -t Plasma/Applet -u package
```

Plasma may cache the old widget until the next login. To apply the update
immediately on a systemd desktop, run `systemctl --user restart plasma-plasmashell.service`.
The desktop and panels will briefly disappear.

## Sensors

The widget samples total CPU usage (`cpu/all/usage`) and the first GPU
reported by Plasma (`gpu/gpu0/usage`) once per second. On a multi-GPU
system, check the device name in the tooltip. The first GPU may be integrated.

Temperature and power readings depend on the driver and hardware. Missing
readings are omitted from the tooltip. Unavailable usage appears as a dash
and is excluded from averages and peaks. History stays in memory.

## Development

Run `tools/check.sh` to validate the metadata, lint the QML, test the panel
readout and install the widget into a temporary directory. On Fedora, install
`qt6-qtdeclarative-devel` and `jq` alongside Plasma. The [CI workflow](.github/workflows/ci.yml)
lists the packages used for a clean environment.

To preview the widget without installing it, use the Plasma SDK viewer.

```sh
plasmoidviewer -c org.kde.panel -a "$PWD/package" -f vertical -l leftedge -s 68x360
```

Pushing a `v<version>` tag matching `KPlugin.Version` in
[metadata.json](package/metadata.json) publishes a GitHub release with a
`.plasmoid` attachment.

## License

[GPL-2.0-or-later](LICENSE)
