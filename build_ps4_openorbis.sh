#!/usr/bin/env bash
set -euo pipefail

# Build libnfs for the PS4 with the OpenOrbis 5.4 SDK and install it.
#
# Usage:
#   ./build_ps4_openorbis.sh
#   OPENORBIS=/path/to/sdk ./build_ps4_openorbis.sh
#   INSTALL_PREFIX=/path/to/staging ./build_ps4_openorbis.sh

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SDK="${OPENORBIS:-/opt/pacbrew/ps4/openorbis}"
DEST="${INSTALL_PREFIX:-$SDK/usr}"
BUILD="${BUILD_DIR:-$ROOT/build-ps4-openorbis}"

if [[ ! -f "$SDK/cmake/ps4.cmake" ]]; then
    echo "OpenOrbis PS4 toolchain not found: $SDK/cmake/ps4.cmake" >&2
    exit 1
fi

rm -rf "$BUILD"
cmake -S "$ROOT" -B "$BUILD" \
    -DCMAKE_TOOLCHAIN_FILE="$SDK/cmake/ps4.cmake" \
    -DCMAKE_PREFIX_PATH="$SDK" \
    -DCMAKE_INSTALL_PREFIX="$DEST" \
    -DCMAKE_BUILD_TYPE=Release

cmake --build "$BUILD" --parallel "$(nproc)"
cmake --install "$BUILD"

echo "Installed libnfs to:"
echo "  $DEST/lib/libnfs.a"
echo "  $DEST/include/nfsc/"
