#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIST_DIR="$ROOT_DIR/dist"
WORK_DIR="${BUILD_WORK_DIR:-$ROOT_DIR/.build-prebuilt}"
BASE_NAME="BlissOS-v20.2-x86_64_tablet-OFFICIAL-vanilla-DesktopAlpha-2026120418"
ISO_NAME="${BASE_NAME}.iso"
DOWNLOAD_URL="https://downloads.sourceforge.net/project/blissos-dev/Official/BlissOS20/Vanilla/$BASE_NAME/$ISO_NAME"
EXPECTED_SHA256="b0f42cd2e3c2f01b300357b20da6a9320853e72e1d409f9e3abe7ee63d2f5041"

mkdir -p "$WORK_DIR" "$DIST_DIR"
ISO_PATH="$WORK_DIR/$ISO_NAME"

if [[ ! -s "$ISO_PATH" ]]; then
  echo "Downloading official Bliss OS 20.2 x86_64 base image..."
  curl --fail --location --retry 3 --retry-delay 3 "$DOWNLOAD_URL" --output "$ISO_PATH"
fi

echo "$EXPECTED_SHA256  $ISO_PATH" | sha256sum --check --status || {
  echo "SHA-256 verification failed for the upstream ISO." >&2
  rm -f "$ISO_PATH"
  exit 1
}

OUTPUT="$DIST_DIR/CarsonOS-Android-BlissOS20.2-base.iso"
cp --reflink=auto "$ISO_PATH" "$OUTPUT"
(
  cd "$DIST_DIR"
  sha256sum "$(basename "$OUTPUT")" > "$(basename "$OUTPUT").sha256"
)

cat > "$DIST_DIR/build-info.txt" <<INFO
Project: CarsonOS-Android
Artifact: CarsonOS-Android-BlissOS20.2-base.iso
Artifact type: verified, unmodified upstream base image
Upstream project: Bliss OS
Upstream version: 20.2 x86_64 tablet vanilla DesktopAlpha
Upstream build: 2026120418
Upstream SHA-256: $EXPECTED_SHA256
Source: $DOWNLOAD_URL

IMPORTANT:
This bootstrap artifact is the original Bliss OS ISO with a CarsonOS project
artifact filename. It has NOT yet been modified, rebranded, or rebuilt as an
independent CarsonOS operating system. The next development stage is to apply
and test CarsonOS-specific boot branding and configuration.
INFO

echo "Verified upstream base image packaged at: $OUTPUT"
