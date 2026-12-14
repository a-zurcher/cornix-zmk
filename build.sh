#!/usr/bin/env bash
# Build the firmware locally and put the .uf2 files in firmware/.
# Usage: ./build.sh [left] [right] [reset]   (default: all three)
#        ./build.sh -p left                  (pristine build: start from scratch)
# The first run sets up .zmk-ws/ (Zephyr, ZMK, the SDK: a few GB). Nothing is written outside the repo.
set -euo pipefail

REPO=$(cd "$(dirname "$0")" && pwd)
WS=$REPO/.zmk-ws
OUT=$REPO/firmware

export UV_CACHE_DIR=$WS/.uv-cache

setup() {
    local missing=()
    for c in cmake ninja dtc gcc git protoc uv curl; do command -v "$c" >/dev/null || missing+=("$c"); done
    if [ ${#missing[@]} -gt 0 ]; then
        echo "Missing: ${missing[*]}. Install with:" >&2
        echo "  sudo dnf install cmake ninja-build dtc gcc git protobuf-compiler uv curl" >&2
        exit 1
    fi
    echo "== one-time setup in .zmk-ws/ (a few GB, takes a while)"
    mkdir -p "$WS/config" && cd "$WS"
    cp "$REPO/config/west.yml" config/west.yml
    [ -d .venv ] || uv venv
    source .venv/bin/activate
    uv pip install west protobuf grpcio-tools
    [ -d .west ] || west init -l config
    west update
    uv pip install -r zephyr/scripts/requirements-base.txt
    local sdk url
    sdk=$(cat zephyr/SDK_VERSION)
    url=https://github.com/zephyrproject-rtos/sdk-ng/releases/download/v$sdk
    rm -rf "zephyr-sdk-$sdk"
    curl -fL "$url/zephyr-sdk-${sdk}_linux-x86_64_minimal.tar.xz" | tar xJ
    curl -fL "$url/toolchain_linux-x86_64_arm-zephyr-eabi.tar.xz" | tar xJ -C "zephyr-sdk-$sdk"
    touch .setup-done
    echo "== setup done"
}
ready() {   # set up already (by this script or by hand)?
    [ -f "$WS/.setup-done" ] && return 0
    [ -f "$WS/zephyr/SDK_VERSION" ] && [ -d "$WS/zephyr-sdk-$(cat "$WS/zephyr/SDK_VERSION")/arm-zephyr-eabi" ] \
        && [ -f "$WS/.venv/bin/activate" ] && touch "$WS/.setup-done"
}
ready || setup

PRISTINE=()
if [ "${1:-}" = "-p" ]; then PRISTINE=(-p); shift; fi
TARGETS=("$@")
[ ${#TARGETS[@]} -gt 0 ] || TARGETS=(left right reset)

cd "$WS"
source .venv/bin/activate
export Zephyr_ROOT=$WS/zephyr
export ZEPHYR_SDK_INSTALL_DIR=$WS/zephyr-sdk-$(cat zephyr/SDK_VERSION)
# config/west.yml changed (e.g. a Renovate update)? sync it and fetch the new versions
if ! cmp -s "$REPO/config/west.yml" config/west.yml; then
    cp "$REPO/config/west.yml" config/west.yml
    west update
    PRISTINE=(-p)
fi

COMMON=(-DZMK_CONFIG="$REPO/config" -DZMK_EXTRA_MODULES="$REPO")
mkdir -p "$OUT" build

build_one() {
    local t=$1 args
    case $t in
        left)  args=(-b cornix_left//zmk -S studio-rpc-usb-uart -- -DSHIELD=cornix_indicator) ;;
        right) args=(-b cornix_right//zmk -- -DSHIELD=cornix_indicator) ;;
        reset) args=(-b cornix_right//zmk -- -DSHIELD=settings_reset) ;;
    esac
    west build "${PRISTINE[@]}" -s zmk/app -d "build/$t" "${args[@]}" "${COMMON[@]}" \
        && cp "build/$t/zephyr/zmk.uf2" "$OUT/cornix_$t.uf2"
}

for t in "${TARGETS[@]}"; do
    case $t in left|right|reset) ;; *) echo "Unknown target: $t (use left, right or reset)" >&2; exit 1 ;; esac
done

# all targets at once, each logging to build/<target>.log
declare -A PIDS
for t in "${TARGETS[@]}"; do
    echo "== $t (log: .zmk-ws/build/$t.log)"
    build_one "$t" > "build/$t.log" 2>&1 &
    PIDS[$t]=$!
done

FAILED=0
for t in "${TARGETS[@]}"; do
    if wait "${PIDS[$t]}"; then
        echo "ok   $t"
    else
        echo "FAIL $t - last lines of .zmk-ws/build/$t.log:" >&2
        tail -n 20 "build/$t.log" >&2
        FAILED=1
    fi
done
[ $FAILED -eq 0 ] || exit 1

echo
ls -1 "$OUT"/*.uf2
