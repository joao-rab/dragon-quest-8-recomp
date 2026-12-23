#!/bin/sh
# Builds DragonQuestVIII-Setup.exe with mingw-w64 or llvm-mingw (Linux or Windows' MSYS shell):
#   sh build_setup.sh [out.exe]
#   KIT_VERSION=1.0 LLVM_MINGW=<llvm-mingw folder> sh build_setup.sh
# The setup installs DragonQuestVIII.exe from beside itself (the Windows ZIP carries both), so nothing is embedded.
set -e
cd "$(dirname "$0")"
OUT="${1:-../../DragonQuestVIII-Setup.exe}"
KIT_VERSION="${KIT_VERSION:-1.0}"
if [ -n "$LLVM_MINGW" ]; then P="$LLVM_MINGW/bin/x86_64-w64-mingw32-"; CC="${P}clang"; else P="x86_64-w64-mingw32-"; CC="${P}gcc"; fi
"${P}windres" setup.rc -O coff -o setup.res
"$CC" -O2 -Wall -Wno-unused-parameter -municode -mwindows "-DKIT_VERSION=L\"$KIT_VERSION\"" setup.c setup.res -o "$OUT" \
  -lcomctl32 -lcomdlg32 -lshell32 -lole32 -luuid -lbcrypt -static
rm -f setup.res
echo "built $OUT (v$KIT_VERSION)"
