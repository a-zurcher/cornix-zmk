# Cornix ZMK

[ZMK](https://zmk.dev) firmware for the Jezail Funder Cornix, with the status LEDs on.
Keymap and knobs: `config/cornix.keymap`. The computer uses the German (QWERTZ) layout.

## Layers

![Base layer](images/base.svg)

![Orange layer](images/orange.svg)

On a German layout, `; = '` are sent as Shift+`,` / Shift+`0` / Shift+`#`, so they print what's on the keycaps.

![Raise layer](images/raise.svg)

![Green layer](images/green.svg)

## LEDs

When a Bluetooth profile connects, the left half shows its color: 1 green, 2 red, 3 blue.
Both halves show their battery level at startup and blink red when it's low. Cyan = USB has priority.
The LEDs switch off when idle to save battery.

## Build locally (Fedora)

One-time setup (a few GB of downloads):

```bash
sudo dnf install cmake ninja-build dtc gcc git protobuf-compiler uv

REPO=$PWD   # run from this repo
mkdir -p ~/zmk-ws && cp -r config ~/zmk-ws/ && cd ~/zmk-ws

uv venv && source .venv/bin/activate
uv pip install west protobuf grpcio-tools

west init -l config
west update
west zephyr-export
uv pip install -r zephyr/scripts/requirements-base.txt
west sdk install -t arm-zephyr-eabi
```

Build (from `~/zmk-ws`, environment active; drop `-p` for faster rebuilds):

```bash
west build -p -s zmk/app -d build/left -b cornix_left//zmk -S studio-rpc-usb-uart -- -DSHIELD=cornix_indicator -DZMK_CONFIG="$REPO/config" -DZMK_EXTRA_MODULES="$REPO"
west build -p -s zmk/app -d build/right -b cornix_right//zmk -- -DSHIELD=cornix_indicator -DZMK_CONFIG="$REPO/config" -DZMK_EXTRA_MODULES="$REPO"
west build -p -s zmk/app -d build/reset -b cornix_right//zmk -- -DSHIELD=settings_reset -DZMK_CONFIG="$REPO/config" -DZMK_EXTRA_MODULES="$REPO"
```

The firmware is in `~/zmk-ws/build/{left,right,reset}/zephyr/zmk.uf2`. Next time, start with
`cd ~/zmk-ws && source .venv/bin/activate` and set `REPO` to this repo's path.
If you change `config/west.yml`, copy it to `~/zmk-ws/config/` and run `west update` there.
GitHub also builds on every push (**Actions → Artifacts**).

## Flash

Double-press reset (or Green + Q for the left half, Green + P for the right), then copy
`cornix_left.uf2` to the left half and `cornix_right.uf2` to the right.

Coming from RMK or the stock firmware: flash `cornix_reset.uf2` to both halves first, forget "Cornix"
in your devices' Bluetooth settings, then flash and pair again. Later layout changes keep your pairings.