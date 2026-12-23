#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

required_files=(
  "README.md"
  "build/Dockerfile"
  "scripts/build.sh"
)

for file in "${required_files[@]}"; do
  if [[ ! -f "$file" ]]; then
    printf 'Missing required project file: %s\n' "$file" >&2
    exit 1
  fi
done

bash -n scripts/build.sh
bash -n scripts/check.sh

printf 'CarsonOS-Android scaffold checks passed.\n'
printf 'Note: these checks do not build a bootable ISO.\n'
