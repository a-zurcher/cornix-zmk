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

```bash
sudo dnf install cmake ninja-build dtc gcc python3-pip protobuf-compiler
pip install --user west
west init -l config && west update && west zephyr-export
pip install --user -r zephyr/scripts/requirements-base.txt
west sdk install -t arm-zephyr-eabi

west build -p -s zmk/app -d build/left -b cornix_left//zmk -S studio-rpc-usb-uart -- -DSHIELD=cornix_indicator -DZMK_CONFIG=$PWD/config
west build -p -s zmk/app -d build/right -b cornix_right//zmk -- -DSHIELD=cornix_indicator -DZMK_CONFIG=$PWD/config
```

The firmware is `build/left/zephyr/zmk.uf2` and `build/right/zephyr/zmk.uf2`.
GitHub also builds on every push (**Actions → Artifacts**).

## Flash

Double-press reset (or Green + Q for the left half, Green + P for the right), then copy
`cornix_left.uf2` to the left half and `cornix_right.uf2` to the right.

Coming from RMK or the stock firmware: flash `cornix_reset.uf2` to both halves first, forget "Cornix"
in your devices' Bluetooth settings, then flash and pair again. Later layout changes keep your pairings.
