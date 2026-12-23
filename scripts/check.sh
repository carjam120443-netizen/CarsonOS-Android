#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

required_files=(
  "README.md"
  "build/Dockerfile"
  "config/upstream.env"
  "scripts/build.sh"
  "scripts/check.sh"
  "scripts/preflight.sh"
  "scripts/setup-host.sh"
  ".github/workflows/ci.yml"
  ".github/workflows/build-iso.yml"
)

for file in "${required_files[@]}"; do
  if [[ ! -f "$file" ]]; then
    printf 'Missing required project file: %s\n' "$file" >&2
    exit 1
  fi
done

for script in scripts/*.sh; do
  bash -n "$script"
done

grep -q '^BLISS_MANIFEST_REVISION="[0-9a-f]\{40\}"$' config/upstream.env
grep -q '^BLISS_BUILD_TARGET="bliss_x86_64_tablet-userdebug"$' config/upstream.env
grep -q 'runs-on: \[self-hosted, linux, x64, carsonos-android-build\]' .github/workflows/build-iso.yml
grep -q 'upload-artifact@v4' .github/workflows/build-iso.yml

echo "CarsonOS-Android checks passed."
echo "The ISO workflow requires a correctly provisioned self-hosted Linux runner."
