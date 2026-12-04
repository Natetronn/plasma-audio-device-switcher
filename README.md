<p align="center"><img src="assets/logo.svg" width="128" alt="Audio Device Switcher logo"></p>

# Audio Device Switcher

A KDE Plasma 6 widget for switching the default audio output device with one click, from the panel or the desktop.

## Features

- **Display modes**
  - Icons and text: a button per output device
  - Icons only: compact buttons; hover for the device name
  - Text only: buttons with the device name
  - Single icon with popup menu: one panel icon that shows the current device and opens a list of all outputs when clicked
- **Icon size**: automatic, small, medium or large
- **Icon style**: colour, monochrome (follows the panel's text colour) or grayscale
- Scroll over the widget to switch to the next or previous device (can be turned off)
- Hides outputs with nothing connected (for example the extra HDMI/DisplayPort outputs many laptops have); can be turned off
- Layout follows the panel: a row on horizontal panels and the desktop, a column on vertical panels (or force either)

Device icons follow the type of the active port (speakers, headphones, HDMI and so on).

## Requirements

- Plasma 6
- PipeWire or PulseAudio, with Plasma's audio volume support (`plasma-pa`) installed (it is on almost every Plasma desktop)

## Install

### From the KDE Store

Right-click the panel or desktop → **Add Widgets…** → **Get New Widgets** → **Download New Plasma Widgets**, then search for **Audio Device Switcher**. It's also on the web at [store.kde.org/p/2383155](https://store.kde.org/p/2383155/).

### From a `.plasmoid` file

Right-click the panel or desktop → **Add Widgets…** → **Get New Widgets** → **Install Widget From Local File…**, then pick the `.plasmoid` file.

### From source

```sh
git clone https://github.com/Natetronn/plasma-audio-device-switcher.git
cd plasma-audio-device-switcher
./install.sh
systemctl --user restart plasma-plasmashell
```

`install.sh` installs the widget for your user (or upgrades it if it is already installed) with `kpackagetool6`. Then add **Audio Device Switcher** from **Add Widgets…**.

To install system-wide instead, for example when packaging:

```sh
cmake -B build -S . -DCMAKE_INSTALL_PREFIX=/usr
cmake --build build
sudo cmake --install build
```

### Uninstall

```sh
kpackagetool6 -t Plasma/Applet -r io.github.natetronn.audiodeviceswitcher
```

## Building a release

```sh
./pack.sh
```

This creates `audio-device-switcher-v<version>.plasmoid` from `package/`, using the version in `package/metadata.json`. It needs `jq` and `zip`.

## Support

The widget is free. If you find it useful and want to say thanks, you can [buy me a coffee on Ko-fi](https://ko-fi.com/natetronn). It's entirely optional.

## Credits

Originally created by [Andreas Krutzler](https://github.com/akrutzler/plasma-audio-device-switcher) for Plasma 5, with a vertical layout option by Peter Jacobs. Ported to Plasma 6 and maintained by Nathan Doyle.

## License

GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL (the usual KDE licence: GPL version 2 or 3, or a later version accepted by KDE e.V.). See [`LICENSES/`](LICENSES/); [`LICENSE`](LICENSE) is the GPL-2.0 text. The widget's metadata names GPL-2.0, since Plasma's About page can only show a single licence.
