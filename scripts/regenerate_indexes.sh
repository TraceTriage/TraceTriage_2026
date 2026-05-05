#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
RC_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
PACKAGE_ROOT="${PACKAGE_ROOT:-$RC_ROOT/release_package_full}"
OUT_DIR="$RC_ROOT/indexes"

mkdir -p "$OUT_DIR"

{
  printf 'rel_path\n'
  find "$PACKAGE_ROOT" -type f | sed "s#^$PACKAGE_ROOT/##" | sort
} > "$OUT_DIR/release_full_file_index.csv"

printf 'note\nsource-side index removed from reviewer package; use release_full_file_index.csv for package-relative public file inventory\n' > "$OUT_DIR/data_file_index.csv"
printf 'note\nsource-side experiment log index removed from reviewer package\n' > "$OUT_DIR/experiment_log_index.csv"
printf 'note\nsource-side report index removed from reviewer package; materialized reports are under release_package_full/reports/openroad\n' > "$OUT_DIR/rpt_source_index.csv"
printf 'note\nsource-side API trace index removed from reviewer package; API experiments are optional and opt-in only\n' > "$OUT_DIR/llm_api_trace_index.csv"

echo "[done] regenerated reviewer-safe indexes under $OUT_DIR"
