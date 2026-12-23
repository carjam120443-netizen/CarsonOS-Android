#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../config/upstream.env
source "$ROOT_DIR/config/upstream.env"

BUILD_ROOT="${BUILD_ROOT:-$HOME/carsonos-android-build}"
SOURCE_DIR="${SOURCE_DIR:-$BUILD_ROOT/source}"
JOBS="${BUILD_JOBS:-$(nproc)}"
DATE_TAG="$(date -u +%Y%m%d-%H%M%S)"
DIST_DIR="$ROOT_DIR/dist"

if ! [[ "$JOBS" =~ ^[1-9][0-9]*$ ]]; then
  echo "BUILD_JOBS must be a positive integer." >&2
  exit 2
fi

export PATH="$HOME/bin:$HOME/.cargo/bin:$PATH"

for tool in git repo java rustc cargo; do
  command -v "$tool" >/dev/null 2>&1 || {
    printf 'Missing build tool: %s. Run scripts/setup-host.sh first.\n' "$tool" >&2
    exit 1
  }
done

export BLISS_BUILD_VARIANT="$BLISS_BUILD_VARIANT"

BUILD_ROOT="$BUILD_ROOT" bash "$ROOT_DIR/scripts/preflight.sh" --full
mkdir -p "$BUILD_ROOT"
mkdir -p "$SOURCE_DIR"

if [[ ! -d "$SOURCE_DIR/.repo" ]]; then
  if [[ -n "$(find "$SOURCE_DIR" -mindepth 1 -maxdepth 1 -print -quit)" ]]; then
    echo "SOURCE_DIR exists and is not empty, but has no .repo directory: $SOURCE_DIR" >&2
    exit 1
  fi
  repo init -u "$BLISS_MANIFEST_URL" -b "$BLISS_MANIFEST_REVISION" --git-lfs "$SOURCE_DIR"
else
  echo "Reusing existing repo checkout at $SOURCE_DIR"
  repo init -u "$BLISS_MANIFEST_URL" -b "$BLISS_MANIFEST_REVISION" --git-lfs "$SOURCE_DIR"
fi

cd "$SOURCE_DIR"
actual_manifest_revision="$(git -C .repo/manifests rev-parse HEAD)"
if [[ "$actual_manifest_revision" != "$BLISS_MANIFEST_REVISION" ]]; then
  printf 'Manifest revision mismatch: expected %s, got %s.\n' \
    "$BLISS_MANIFEST_REVISION" "$actual_manifest_revision" >&2
  exit 1
fi

repo sync -c --force-sync --no-tags --no-clone-bundle -j4 --optimized-fetch --prune

echo "Starting CarsonOS-Android base build:"
echo "  Android release: $BLISS_ANDROID_RELEASE"
echo "  Build target:    $BLISS_BUILD_TARGET"
echo "  Variant:         $BLISS_BUILD_VARIANT"
echo "  Parallel jobs:   $JOBS"

(
  cd "$SOURCE_DIR"
  # shellcheck source=/dev/null
  source build/envsetup.sh
  lunch "$BLISS_BUILD_TARGET"
  m -j"$JOBS"
)

mapfile -t iso_candidates < <(find "$SOURCE_DIR/out/target/product" -type f -iname '*.iso' -print 2>/dev/null | sort)
if (( ${#iso_candidates[@]} == 0 )); then
  echo "Build finished without producing an ISO. Refusing to publish a placeholder." >&2
  echo "Inspect the build log and upstream output for the correct ISO target." >&2
  exit 1
fi

mkdir -p "$DIST_DIR"
if (( ${#iso_candidates[@]} > 1 )); then
  echo "Multiple ISO files were produced; selecting the newest:"
  printf '  %s\n' "${iso_candidates[@]}"
  ISO_SOURCE="$(ls -t "${iso_candidates[@]}" | head -n 1)"
else
  ISO_SOURCE="${iso_candidates[0]}"
fi

ISO_NAME="CarsonOS-Android-Android${BLISS_ANDROID_RELEASE}-x86_64-${BLISS_BUILD_VARIANT}-${DATE_TAG}.iso"
cp -- "$ISO_SOURCE" "$DIST_DIR/$ISO_NAME"
sha256sum "$DIST_DIR/$ISO_NAME" > "$DIST_DIR/$ISO_NAME.sha256"
cat > "$DIST_DIR/build-info.txt" <<INFO
Project: CarsonOS-Android
Base: Bliss OS
Android release: $BLISS_ANDROID_RELEASE
Manifest URL: $BLISS_MANIFEST_URL
Manifest revision: $BLISS_MANIFEST_REVISION
Build target: $BLISS_BUILD_TARGET
Variant: $BLISS_BUILD_VARIANT
Source ISO: $ISO_SOURCE
Output ISO: $ISO_NAME
INFO

file "$DIST_DIR/$ISO_NAME"
echo "ISO created: $DIST_DIR/$ISO_NAME"
