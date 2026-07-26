#!/bin/bash
set -euo pipefail

LIBSMB2_VERSION="6.1.0"
LIBSMB2_COMMIT="b1b3887993e0cee5242d7fdebc116a0578bf29b8"
ABI="arm64-v8a"
OHOS_PLATFORM_LEVEL="${OHOS_PLATFORM_LEVEL:-13}"
OHOS_SDK="${OHOS_SDK:-/Applications/DevEco-Studio.app/Contents/sdk}"
NDK_ROOT="$OHOS_SDK/default/openharmony/native"
CMAKE="$NDK_ROOT/build-tools/cmake/bin/cmake"
NINJA="$NDK_ROOT/build-tools/cmake/bin/ninja"
TOOLCHAIN="$NDK_ROOT/build/cmake/ohos.toolchain.cmake"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BUILD_ROOT="$SCRIPT_DIR/build"
SOURCE_DIR="$BUILD_ROOT/libsmb2-$LIBSMB2_COMMIT"
BUILD_DIR="$BUILD_ROOT/arm64-v8a"
OUTPUT_DIR="$SCRIPT_DIR/libs/$ABI"
ARCHIVE="$BUILD_ROOT/libsmb2-$LIBSMB2_COMMIT.tar.gz"
URL="https://github.com/sahlberg/libsmb2/archive/$LIBSMB2_COMMIT.tar.gz"

for tool in "$CMAKE" "$NINJA" "$TOOLCHAIN"; do
  if [ ! -e "$tool" ]; then
    echo "Required OHOS build tool not found: $tool" >&2
    exit 1
  fi
done

mkdir -p "$BUILD_ROOT" "$OUTPUT_DIR"

if [ ! -f "$ARCHIVE" ]; then
  curl --fail --location "$URL" --output "$ARCHIVE"
fi

if [ ! -d "$SOURCE_DIR" ]; then
  tar -xzf "$ARCHIVE" -C "$BUILD_ROOT"
fi

if ! grep -q "poll_result" "$SOURCE_DIR/lib/sync.c"; then
  patch -d "$SOURCE_DIR" -p1 \
    < "$SCRIPT_DIR/patches/libsmb2-retry-poll-eintr.patch"
fi

if ! grep -q "smb2_share_enum_sync" "$SOURCE_DIR/lib/sync.c"; then
  patch -d "$SOURCE_DIR" -p1 \
    < "$SCRIPT_DIR/patches/libsmb2-share-enum-sync.patch"
fi

"$CMAKE" \
  -S "$SOURCE_DIR" \
  -B "$BUILD_DIR" \
  -G Ninja \
  -DCMAKE_MAKE_PROGRAM="$NINJA" \
  -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN" \
  -DOHOS_ARCH="$ABI" \
  -DOHOS_PLATFORM_LEVEL="$OHOS_PLATFORM_LEVEL" \
  -DCMAKE_BUILD_TYPE=Release \
  -DBUILD_SHARED_LIBS=ON \
  -DENABLE_EXAMPLES=OFF

"$CMAKE" --build "$BUILD_DIR" --parallel

cp "$BUILD_DIR/lib/libsmb2.so.$LIBSMB2_VERSION" \
  "$OUTPUT_DIR/libsmb2.so"

"$NDK_ROOT/llvm/bin/llvm-strip" "$OUTPUT_DIR/libsmb2.so"

echo "Built $OUTPUT_DIR/libsmb2.so"
