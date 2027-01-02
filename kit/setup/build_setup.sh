#!/bin/sh
# Build the single Windows program (DragonQuestVIII.exe: the game and its graphical setup) from an already patched
# Zakuro checkout (zakuro-local.patch, recomplauncher.patch and kit/setup/standalone.patch).
# Usage: sh kit/setup/build_setup.sh /path/to/runtime /path/to/target v1.0
set -eu
runtime=$(cd "$1" && pwd)
mkdir -p "$2"
target=$(cd "$2" && pwd)
version=${3#v}
cd "$(dirname "$0")"
objects=$(mktemp -d)
trap 'rm -rf "$objects"' EXIT
prefix=x86_64-w64-mingw32
"$prefix-windres" -I . setup.rc -O coff -o "$objects/setup.res"
"$prefix-gcc" -O2 -Wall -Wno-unused-parameter "-DKIT_VERSION=L\"${version%%-*}\"" -c setup.c -o "$objects/setup.o"

# Only the final executable needs the GUI objects and Win32 libraries.
# Include the object digest in Cargo's fingerprint on cached builds.
digest=$(cat "$objects/setup.o" "$objects/setup.res" | sha256sum | cut -c1-16)
cd "$runtime"
RUSTFLAGS='-C link-self-contained=no' CARGO_PROFILE_RELEASE_DEBUG=0 CARGO_PROFILE_RELEASE_STRIP=true \
  ZAKURO_KIT_VERSION="$version" cargo +"${RUST_VERSION:-1.100.1}" rustc --target-dir "$target" \
  --locked --release --target x86_64-pc-windows-gnu -p zakuro-game --bin LaytonMiracleMask -- \
  -C "metadata=setup-$digest" -C "link-arg=$objects/setup.o" -C "link-arg=$objects/setup.res" \
  -C link-args="-lcomctl32 -lcomdlg32 -lshell32 -lole32 -luuid -lgdi32 -luser32 -lbcrypt -lmingwex -lmsvcrt -lkernel32 -lgcc"
