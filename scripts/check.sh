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
  "scripts/package-prebuilt.sh"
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
grep -q 'runs-on: ubuntu-24.04' .github/workflows/build-iso.yml
grep -q 'scripts/package-prebuilt.sh' .github/workflows/build-iso.yml
grep -q 'upload-artifact@v4' .github/workflows/build-iso.yml
grep -q '^EXPECTED_SIDECAR_SHA256=' scripts/package-prebuilt.sh

echo "CarsonOS-Android checks passed."
echo "The hosted workflow verifies and packages the official Bliss OS 20.2 base ISO."
echo "The current artifact is not yet a customized CarsonOS operating system."
