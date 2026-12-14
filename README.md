# Cornix ZMK

[ZMK](https://zmk.dev) firmware for the Jezail Funder Cornix, with the status LEDs on. Keymap and knobs: `config/cornix.keymap`.

Set the computer to a US-based layout so the keys print what the keycaps show. For accents (é è ç ä ö ü ß …) on AltGr, use **EurKEY** (Fedora: built in; Android: the *More Physical Keyboard Layouts* app) or **English (intl., with AltGr dead keys)**.

## Layers

![Base layer](images/base.svg)

![Orange layer](images/orange.svg)

![Raise layer](images/raise.svg)

![Green layer](images/green.svg)

## LEDs

When a Bluetooth profile connects, the left half shows its color: 1 green, 2 red, 3 blue. Both halves show their battery level at startup and blink red when it's low. Cyan = USB has priority. The LEDs switch off when idle to save battery.

## Build locally (Fedora)

Install the tools once:

```bash
sudo dnf install cmake ninja-build dtc gcc git protobuf-compiler uv curl
```

The first `./build.sh` sets up `.zmk-ws/` inside this repo (Zephyr, ZMK and the SDK: a few GB, git-ignored); nothing is written to your home folder. Delete `.zmk-ws/` to start over.

From the repo root:

```bash
./build.sh            # left, right and reset
./build.sh left       # just the left half (enough for keymap changes)
```

The halves build in parallel; the firmware lands in `firmware/` (`cornix_left.uf2`, `cornix_right.uf2`, `cornix_reset.uf2`) and the build logs in `.zmk-ws/build/<half>.log`. Add `-p` (`./build.sh -p left`) to build from scratch. Changes to `config/west.yml` are picked up automatically. GitHub also builds on every push (**Actions → Artifacts**).

## Flash

Double-press reset (or Green + Q for the left half, Green + P for the right), then copy `cornix_left.uf2` to the left half and `cornix_right.uf2` to the right.

Coming from RMK or the stock firmware: flash `cornix_reset.uf2` to both halves first, forget "Cornix" in your devices' Bluetooth settings, then flash and pair again. Later layout changes keep your pairings.