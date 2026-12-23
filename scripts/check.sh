#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

required_files=(
  "README.md"
  "build/Dockerfile"
  "config/upstream.env"
  "scripts/build.sh"
  "scripts/preflight.sh"
)

for file in "${required_files[@]}"; do
  if [[ ! -f "$file" ]]; then
    printf 'Missing required project file: %s\n' "$file" >&2
    exit 1
  fi
done

bash -n scripts/build.sh
bash -n scripts/check.sh
bash -n scripts/preflight.sh

grep -q '^BLISS_MANIFEST_REVISION="[0-9a-f]\{40\}"$' config/upstream.env
grep -q '^BLISS_BUILD_TARGET="bliss_x86_64_tablet-userdebug"$' config/upstream.env

echo "CarsonOS-Android checks passed."
echo "Run scripts/preflight.sh --metadata-only to verify the upstream pin."
echo "No bootable ISO is built by these checks."
