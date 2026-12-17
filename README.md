# CPU and GPU Load

A compact KDE Plasma 6 panel widget that shows CPU and GPU usage together.
The blue and orange bars make sustained load easy to spot, even on a narrow
vertical panel. The readouts match [Net Meter](https://github.com/Tiaxi/plasma-netmeter).

![Panel readout and 60-second history popup with sample CPU and GPU readings](docs/screenshot.png)

Hover for the CPU and GPU models, recent averages, temperatures and GPU
power draw. Click for separate CPU and GPU charts with current usage,
averages and peaks. Both charts use a fixed 0–100% scale.

## Settings

Right-click the widget and choose **Configure CPU and GPU Load…**.

| Setting | Default | Options |
| --- | --- | --- |
| GPU | First available | Choose a GPU by name and Plasma sensor ID |
| History | 1 minute | 30 seconds, 1 minute, 2 minutes or 5 minutes |
| Tooltip | Temperatures and power shown | Hide these readings |
| Colors | Blue CPU, orange GPU | Choose each color independently |
| Panel font scale | 100% | 75–150%, subject to available space |
| Usage bars | Shown | Hide both bars for a smaller readout |

## Install

Requires KDE Plasma 6 and its system monitor service (`ksystemstats`).
On Linux, CPU model detection also uses Plasma 5 Support (`plasma5support`)
and `grep` to read the model from `/proc/cpuinfo` once at startup.

Download the `.plasmoid` from the [latest release](https://github.com/Tiaxi/plasma-loadmeter/releases/latest)
and install it with **Add Widgets… → Get New Widgets… → Install Widget From Local File…**.
Alternatively, install from source with the following commands.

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

The widget samples total CPU usage and the selected GPU once per second.
Automatic mode chooses the lowest numbered GPU with a usage sensor.
A manual selection follows the Plasma sensor ID, such as `gpu1`. If that ID
disappears, the widget shows it as unavailable. Changing GPUs resets the GPU
history. Widening the history window reveals up to five minutes of earlier samples.

Temperature and power readings depend on the driver and hardware. Missing
readings are omitted from the tooltip. Unavailable usage appears as a dash
and is excluded from averages and peaks. History stays in memory.

## Development

Run `tools/check.sh` to validate metadata and settings, lint the QML, run tests and install the widget into a temporary directory. On Fedora, install
`qt6-qtdeclarative-devel`, `libxml2` and `jq` alongside Plasma. The [CI workflow](.github/workflows/ci.yml)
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
