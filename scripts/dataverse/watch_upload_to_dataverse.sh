#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ARTIFACT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
UPLOAD_DIR="${UPLOAD_DIR:-$ARTIFACT_ROOT/dataverse_upload}"
DATAVERSE_SERVER="${DATAVERSE_SERVER:-https://dataverse.harvard.edu}"
DATASET_PID="${DATASET_PID:-}"
DATASET_ID="${DATASET_ID:-}"
POLL_SECONDS="${POLL_SECONDS:-30}"
STATE_FILE="${STATE_FILE:-$UPLOAD_DIR/.uploaded_files}"

if [ -z "${DATAVERSE_API_TOKEN:-}" ]; then
  echo "DATAVERSE_API_TOKEN is required. Export it in your shell; do not put it in this script." >&2
  exit 2
fi

if [ -z "$DATASET_PID" ] && [ -z "$DATASET_ID" ]; then
  echo "DATASET_PID or DATASET_ID is required." >&2
  exit 2
fi

if [ -n "$DATASET_PID" ]; then
  DATASET_REF=":persistentId"
  DATASET_QUERY="persistentId=$DATASET_PID"
else
  DATASET_REF="$DATASET_ID"
  DATASET_QUERY=""
fi

mkdir -p "$UPLOAD_DIR"
touch "$STATE_FILE"

already_uploaded() {
  grep -Fxq "$1" "$STATE_FILE"
}

mark_uploaded() {
  printf '%s\n' "$1" >> "$STATE_FILE"
}

upload_one() {
  local file="$1"
  local base
  base="$(basename "$file")"
  if already_uploaded "$base"; then
    return 0
  fi
  echo "[watch-upload] upload $base"
  curl --fail --show-error --location \
    -H "X-Dataverse-key: $DATAVERSE_API_TOKEN" \
    -X POST \
    -F "file=@${file}" \
    -F "jsonData={\"description\":\"TraceTriage submission artifact file: ${base}\",\"directoryLabel\":\"tracetriage_artifact_2026\"}" \
    "$DATAVERSE_SERVER/api/datasets/$DATASET_REF/add${DATASET_QUERY:+?$DATASET_QUERY}"
  mark_uploaded "$base"
}

is_stable_regular_file() {
  local file="$1"
  local s1 s2
  s1="$(stat -c '%s' "$file")"
  sleep 5
  s2="$(stat -c '%s' "$file")"
  [ "$s1" = "$s2" ]
}

is_completed_part() {
  local file="$1"
  local base prefix num next
  base="$(basename "$file")"
  case "$base" in
    *.part[0-9][0-9][0-9])
      prefix="${file%part???}"
      num="${base##*.part}"
      next="$(printf '%spart%03d' "$prefix" "$((10#$num + 1))")"
      [ -f "$next" ] && return 0
      [ -f "$UPLOAD_DIR/.packaging_done" ] && is_stable_regular_file "$file" && return 0
      return 1
      ;;
    *)
      is_stable_regular_file "$file"
      ;;
  esac
}

while true; do
  shopt -s nullglob
  for file in "$ARTIFACT_ROOT"/DATAVERSE_FILE_GUIDE.md "$UPLOAD_DIR"/tracetriage_*.tar.gz "$UPLOAD_DIR"/tracetriage_*.tar.gz.part* "$UPLOAD_DIR"/checksums_sha256.txt; do
    [ -f "$file" ] || continue
    if is_completed_part "$file"; then
      upload_one "$file"
    fi
  done
  shopt -u nullglob

  if [ -f "$UPLOAD_DIR/.packaging_done" ]; then
    pending=0
    shopt -s nullglob
    for file in "$ARTIFACT_ROOT"/DATAVERSE_FILE_GUIDE.md "$UPLOAD_DIR"/tracetriage_*.tar.gz "$UPLOAD_DIR"/tracetriage_*.tar.gz.part* "$UPLOAD_DIR"/checksums_sha256.txt; do
      base="$(basename "$file")"
      already_uploaded "$base" || pending=1
    done
    shopt -u nullglob
    if [ "$pending" -eq 0 ]; then
      echo "[watch-upload] all packaged files uploaded"
      exit 0
    fi
  fi

  sleep "$POLL_SECONDS"
done
