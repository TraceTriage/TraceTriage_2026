#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ARTIFACT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
OUT_DIR="${OUT_DIR:-$ARTIFACT_ROOT/dataverse_upload}"
PART_SIZE="${PART_SIZE:-2400M}"

mkdir -p "$OUT_DIR"

echo "[package] artifact_root=$ARTIFACT_ROOT"
echo "[package] out_dir=$OUT_DIR"
echo "[package] part_size=$PART_SIZE"

make_tar() {
  local out="$1"
  shift
  echo "[package] writing $out"
  tar -C "$ARTIFACT_ROOT" -czf "$OUT_DIR/$out" "$@"
}

make_split_tar() {
  local prefix="$1"
  shift
  echo "[package] writing split archive $prefix"
  tar -C "$ARTIFACT_ROOT" -czf - "$@" | split -b "$PART_SIZE" -d -a 3 - "$OUT_DIR/${prefix}.tar.gz.part"
}

rm -f "$OUT_DIR"/tracetriage_*.tar.gz "$OUT_DIR"/tracetriage_*.tar.gz.part* "$OUT_DIR"/checksums_sha256.txt
rm -f "$OUT_DIR"/.packaging_done

make_tar "tracetriage_docs_scripts_metadata.tar.gz" \
  README.md \
  DATAVERSE_FILE_GUIDE.md \
  SUBMISSION_PACKAGE_GUIDE.md \
  NEURIPS_2026_DATASET_SUBMISSION_CHECKLIST.md \
  requirements.txt \
  requirements \
  metadata \
  reports \
  release_package_full/README.md \
  release_package_full/sanitization_summary.json \
  release_package_full/checksums \
  scripts/verify_release_package.py \
  scripts/experiments \
  submitready_workflows/README.md \
  submitready_workflows/docs \
  submitready_workflows/scripts

make_tar "tracetriage_release_package_full_data.tar.gz" \
  release_package_full/data

make_split_tar "tracetriage_release_package_full_logs" \
  release_package_full/logs

make_split_tar "tracetriage_release_package_full_reports" \
  release_package_full/reports

(
  cd "$OUT_DIR"
  sha256sum tracetriage_*.tar.gz tracetriage_*.tar.gz.part* > checksums_sha256.txt
)
date -u +"%Y-%m-%dT%H:%M:%SZ" > "$OUT_DIR/.packaging_done"

echo "[package] wrote:"
find "$OUT_DIR" -maxdepth 1 -type f -printf '%f\n' | sort
echo "[package] done"
