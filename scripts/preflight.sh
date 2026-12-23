#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../config/upstream.env
source "$ROOT_DIR/config/upstream.env"

MODE="${1:---full}"
if [[ "$MODE" != "--full" && "$MODE" != "--metadata-only" ]]; then
  echo "Usage: $0 [--full|--metadata-only]" >&2
  exit 2
fi

command -v git >/dev/null 2>&1 || {
  echo "Missing required command: git" >&2
  exit 1
}

echo "CarsonOS-Android upstream preflight"
echo "Manifest:  $BLISS_MANIFEST_URL"
echo "Branch:    $BLISS_MANIFEST_BRANCH (reference branch)"
echo "Revision:  $BLISS_MANIFEST_REVISION"
echo "Target:    $BLISS_BUILD_TARGET"
echo "Android:   $BLISS_ANDROID_RELEASE"
echo "Variant:   $BLISS_BUILD_VARIANT"

# Verify the exact pinned commit remains fetchable. The branch may advance;
# builds use the immutable commit pin rather than silently following it.
verify_dir="$(mktemp -d)"
trap 'rm -rf "$verify_dir"' EXIT
git -C "$verify_dir" init -q
git -C "$verify_dir" fetch --quiet --depth=1 "$BLISS_MANIFEST_URL" "$BLISS_MANIFEST_REVISION"
fetched_revision="$(git -C "$verify_dir" rev-parse FETCH_HEAD)"
if [[ "$fetched_revision" != "$BLISS_MANIFEST_REVISION" ]]; then
  printf 'Pinned manifest mismatch: expected %s but fetched %s.\n' \
    "$BLISS_MANIFEST_REVISION" "$fetched_revision" >&2
  exit 1
fi

echo "PASS: exact pinned manifest commit is fetchable."

if [[ "$MODE" == "--metadata-only" ]]; then
  echo "Metadata-only mode: build-host resources were not evaluated."
  exit 0
fi

if [[ "$(uname -s)" != "Linux" ]]; then
  echo "A native 64-bit Linux build host is required for the full source build." >&2
  exit 1
fi

if [[ "$(getconf LONG_BIT)" != "64" ]]; then
  echo "A 64-bit host is required." >&2
  exit 1
fi

mem_kib="$(awk '/MemTotal:/ { print $2; exit }' /proc/meminfo)"
mem_gib=$((mem_kib / 1024 / 1024))
if (( mem_gib < BLISS_MIN_RAM_GIB )); then
  printf 'Insufficient RAM: detected %s GiB; upstream documents at least %s GiB.\n' \
    "$mem_gib" "$BLISS_MIN_RAM_GIB" >&2
  exit 1
fi

build_root="${BUILD_ROOT:-$ROOT_DIR/workspace}"
mkdir -p "$build_root"
free_kib="$(df -Pk "$build_root" | awk 'NR == 2 { print $4 }')"
free_gib=$((free_kib / 1024 / 1024))
if (( free_gib < BLISS_MIN_FREE_DISK_GIB )); then
  printf 'Insufficient free disk: detected %s GiB at %s; upstream documents about %s GiB.\n' \
    "$free_gib" "$build_root" "$BLISS_MIN_FREE_DISK_GIB" >&2
  exit 1
fi

echo "PASS: host meets the documented RAM and free-disk baseline."
