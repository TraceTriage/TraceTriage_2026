#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
WF_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
RC_ROOT="$(cd "$WF_ROOT/.." && pwd)"
PY_BIN="${PY_BIN:-python3}"
DRY_RUN=0

if [ "${1:-}" = "--dry-run" ]; then
  DRY_RUN=1
  shift
fi

OUT_PACKAGE="${OUT_PACKAGE:-$RC_ROOT/release_package_full}"
VERIFY_JSON="${VERIFY_JSON:-$RC_ROOT/reports/release_package_full_verification.json}"

run_cmd() {
  if [ "$DRY_RUN" -eq 1 ]; then
    printf '[dry-run] %s\n' "$*"
  else
    eval "$@"
  fi
}

echo "[dataset] output_package=$OUT_PACKAGE"

run_cmd "$PY_BIN \"$RC_ROOT/scripts/verify_release_package.py\" --package-root \"$OUT_PACKAGE\" --write-report \"$VERIFY_JSON\" --report-package-root \"release_package_full\""

echo "[dataset] done"
