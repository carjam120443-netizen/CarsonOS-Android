#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

bash scripts/preflight.sh --full

cat <<'NOTICE'

Upstream selection and host preflight passed.

The full source sync/build pipeline is not implemented yet. No Android source
checkout or ISO was created. The next step is to implement and test a source
sync on a machine that meets the documented upstream requirements, then add
CarsonOS-specific desktop customization and image validation.
NOTICE
