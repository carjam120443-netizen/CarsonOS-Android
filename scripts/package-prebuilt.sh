#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIST_DIR="$ROOT_DIR/dist"
WORK_DIR="${BUILD_WORK_DIR:-$ROOT_DIR/.build-prebuilt}"
BASE_NAME="BlissOS-v20.2-x86_64_tablet-OFFICIAL-vanilla-DesktopAlpha-2026120418"
ISO_NAME="${BASE_NAME}.iso"
DOWNLOAD_URL="https://downloads.sourceforge.net/project/blissos-dev/Official/BlissOS20/Vanilla/$BASE_NAME/$ISO_NAME"
CHECKSUM_URL="${DOWNLOAD_URL}.sha256sum"

# SourceForge's download page publishes this digest for the checksum sidecar
# itself. Verify the sidecar before trusting the ISO digest inside it.
EXPECTED_SIDECAR_SHA256="23f497261ba8278c7ce494afe68e7b54eab93a849777d58a5836a999d6e1dde0"

mkdir -p "$WORK_DIR" "$DIST_DIR"
ISO_PATH="$WORK_DIR/$ISO_NAME"
CHECKSUM_PATH="$WORK_DIR/$ISO_NAME.sha256sum"

echo "Downloading official Bliss OS checksum file..."
curl --fail --location --retry 3 --retry-delay 3 "$CHECKSUM_URL" --output "$CHECKSUM_PATH"

echo "$EXPECTED_SIDECAR_SHA256  $CHECKSUM_PATH" | sha256sum --check --status || {
  echo "The upstream checksum sidecar failed its own SHA-256 verification." >&2
  rm -f "$CHECKSUM_PATH"
  exit 1
}

EXPECTED_ISO_SHA256="$(awk 'NF {print $1; exit}' "$CHECKSUM_PATH" | tr '[:upper:]' '[:lower:]')"
if [[ ! "$EXPECTED_ISO_SHA256" =~ ^[0-9a-f]{64}$ ]]; then
  echo "The verified sidecar does not contain a valid SHA-256 digest." >&2
  exit 1
fi

if [[ ! -s "$ISO_PATH" ]]; then
  echo "Downloading official Bliss OS 20.2 x86_64 base image..."
  curl --fail --location --retry 3 --retry-delay 3 "$DOWNLOAD_URL" --output "$ISO_PATH"
fi

ACTUAL_ISO_SHA256="$(sha256sum "$ISO_PATH" | awk '{print $1}')"
if [[ "$ACTUAL_ISO_SHA256" != "$EXPECTED_ISO_SHA256" ]]; then
  echo "ISO SHA-256 mismatch; removing the unverified download." >&2
  rm -f "$ISO_PATH"
  exit 1
fi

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
Upstream ISO SHA-256: $EXPECTED_ISO_SHA256
Upstream checksum-sidecar SHA-256: $EXPECTED_SIDECAR_SHA256
Source: $DOWNLOAD_URL

IMPORTANT:
This bootstrap artifact is the original Bliss OS ISO with a CarsonOS project
artifact filename. It has NOT yet been modified, rebranded, or rebuilt as an
independent CarsonOS operating system. The next development stage is to apply
and test CarsonOS-specific boot branding and configuration.
INFO

echo "Verified upstream base image packaged at: $OUTPUT"
