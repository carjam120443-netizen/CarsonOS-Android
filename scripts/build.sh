#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

cat <<'NOTICE'
CarsonOS-Android build entry point

The project is currently in its bootstrap stage. No bootable ISO build
has been implemented yet.

Next engineering steps:
  1. Select and pin a supported Bliss OS source manifest and revision.
  2. Confirm the exact x86_64 build target and upstream build instructions.
  3. Measure the required RAM, CPU, and disk resources.
  4. Implement the source sync/build process on a suitably provisioned runner.
  5. Add image validation before publishing any release artifact.

This script intentionally exits without downloading or building an image.
NOTICE
