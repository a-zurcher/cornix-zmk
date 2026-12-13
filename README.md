# Cornix ZMK

[ZMK](https://zmk.dev) firmware for the Jezail Funder Cornix, with the status LEDs on.
Keymap and knobs: `config/cornix.keymap`.

Set the computer to a US-based layout so the keys print what the keycaps show. For accents
(é è ç ä ö ü ß …) on AltGr, use **EurKEY** (Fedora: built in; Android: the *More Physical Keyboard
Layouts* app) or **English (intl., with AltGr dead keys)**.

## Layers

![Base layer](images/base.svg)

![Orange layer](images/orange.svg)

![Raise layer](images/raise.svg)

![Green layer](images/green.svg)

## LEDs

When a Bluetooth profile connects, the left half shows its color: 1 green, 2 red, 3 blue.
Both halves show their battery level at startup and blink red when it's low. Cyan = USB has priority.
The LEDs switch off when idle to save battery.

## Build locally (Fedora)

Everything goes in `.zmk-ws/` inside this repo (git-ignored); nothing is written to your home folder.

One-time setup, from the repo root (a few GB of downloads):

```bash
sudo dnf install cmake ninja-build dtc gcc git protobuf-compiler uv

mkdir -p .zmk-ws && cp -r config .zmk-ws/ && cd .zmk-ws
export UV_CACHE_DIR=$PWD/.uv-cache
uv venv && source .venv/bin/activate
uv pip install west protobuf grpcio-tools
west init -l config && west update
uv pip install -r zephyr/scripts/requirements-base.txt

SDK=$(cat zephyr/SDK_VERSION)
URL=https://github.com/zephyrproject-rtos/sdk-ng/releases/download/v$SDK
curl -L $URL/zephyr-sdk-${SDK}_linux-x86_64_minimal.tar.xz | tar xJ
curl -L $URL/toolchain_linux-x86_64_arm-zephyr-eabi.tar.xz | tar xJ -C zephyr-sdk-$SDK
cd ..
```

Each session, from the repo root:

```bash
cd .zmk-ws && source .venv/bin/activate
export Zephyr_ROOT=$PWD/zephyr ZEPHYR_SDK_INSTALL_DIR=$PWD/zephyr-sdk-$(cat zephyr/SDK_VERSION)
```

Build (from `.zmk-ws`; drop `-p` for faster rebuilds):

```bash
west build -p -s zmk/app -d build/left -b cornix_left//zmk -S studio-rpc-usb-uart -- -DSHIELD=cornix_indicator -DZMK_CONFIG=$PWD/../config -DZMK_EXTRA_MODULES=$PWD/..
west build -p -s zmk/app -d build/right -b cornix_right//zmk -- -DSHIELD=cornix_indicator -DZMK_CONFIG=$PWD/../config -DZMK_EXTRA_MODULES=$PWD/..
west build -p -s zmk/app -d build/reset -b cornix_right//zmk -- -DSHIELD=settings_reset -DZMK_CONFIG=$PWD/../config -DZMK_EXTRA_MODULES=$PWD/..
```

The firmware is in `.zmk-ws/build/{left,right,reset}/zephyr/zmk.uf2`.
If you change `config/west.yml`, copy it to `.zmk-ws/config/` and run `west update` there.
GitHub also builds on every push (**Actions → Artifacts**).

## Flash

Double-press reset (or Green + Q for the left half, Green + P for the right), then copy
`cornix_left.uf2` to the left half and `cornix_right.uf2` to the right.

Coming from RMK or the stock firmware: flash `cornix_reset.uf2` to both halves first, forget "Cornix"
in your devices' Bluetooth settings, then flash and pair again. Later layout changes keep your pairings.
