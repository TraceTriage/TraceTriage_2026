#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ARTIFACT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
UPLOAD_DIR="${UPLOAD_DIR:-$ARTIFACT_ROOT/dataverse_upload}"
DATAVERSE_SERVER="${DATAVERSE_SERVER:-https://dataverse.harvard.edu}"
DATASET_PID="${DATASET_PID:-}"
DATASET_ID="${DATASET_ID:-}"
PUBLISH="${PUBLISH:-0}"

if [ -z "${DATAVERSE_API_TOKEN:-}" ]; then
  echo "DATAVERSE_API_TOKEN is required. Export it in your shell; do not put it in this script." >&2
  exit 2
fi

if [ ! -d "$UPLOAD_DIR" ]; then
  echo "missing upload dir: $UPLOAD_DIR" >&2
  echo "run scripts/dataverse/package_for_dataverse.sh first." >&2
  exit 2
fi

if [ -z "$DATASET_PID" ] && [ -z "$DATASET_ID" ]; then
  echo "DATASET_PID or DATASET_ID is required." >&2
  echo "Create a draft dataset in Harvard Dataverse, then set DATASET_PID=doi:..." >&2
  exit 2
fi

if [ -n "$DATASET_PID" ]; then
  DATASET_REF=":persistentId"
  DATASET_QUERY="persistentId=$DATASET_PID"
else
  DATASET_REF="$DATASET_ID"
  DATASET_QUERY=""
fi

upload_one() {
  local file="$1"
  local base
  base="$(basename "$file")"
  echo "[upload] $base"
  curl --fail --show-error --location \
    -H "X-Dataverse-key: $DATAVERSE_API_TOKEN" \
    -X POST \
    -F "file=@${file}" \
    -F "jsonData={\"description\":\"TraceTriage submission artifact file: ${base}\",\"directoryLabel\":\"tracetriage_artifact_2026\"}" \
    "$DATAVERSE_SERVER/api/datasets/$DATASET_REF/add${DATASET_QUERY:+?$DATASET_QUERY}"
}

for f in "$UPLOAD_DIR"/checksums_sha256.txt "$UPLOAD_DIR"/tracetriage_*.tar.gz "$UPLOAD_DIR"/tracetriage_*.tar.gz.part*; do
  [ -f "$f" ] || continue
  upload_one "$f"
done

if [ "$PUBLISH" = "1" ]; then
  echo "[publish] dataset $DATASET_REF"
  curl --fail --show-error --location \
    -H "X-Dataverse-key: $DATAVERSE_API_TOKEN" \
    -X POST \
    "$DATAVERSE_SERVER/api/datasets/$DATASET_REF/actions/:publish?${DATASET_QUERY:+$DATASET_QUERY&}type=major"
else
  echo "[upload] left as draft. Set PUBLISH=1 only when ready to publish."
fi

echo "[upload] done"
