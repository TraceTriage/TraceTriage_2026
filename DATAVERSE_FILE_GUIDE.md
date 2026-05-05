# TraceTriage Dataverse File Guide

The Harvard Dataverse upload uses archives instead of individual files because
the TraceTriage artifact contains more than 300,000 files. Uploading the
files one by one would be fragile and difficult to review. The archive names
preserve the logical package structure.

## Uploaded Archives

```text
tracetriage_docs_scripts_metadata.tar.gz
```

Contains the reviewer documentation, metadata drafts, verification script,
experiment scripts, requirements, reports JSON, and workflow scripts.

```text
tracetriage_release_package_full_data.tar.gz
```

Contains:

```text
release_package_full/data/
```

This archive includes the 10 dataset directories and their Track-1 strict
manifests and splits.

```text
tracetriage_release_package_full_logs.tar.gz.part000
```

Contains:

```text
release_package_full/logs/
```

This is split-ready even though the current compressed log archive fits in
one part.

```text
tracetriage_release_package_full_reports.tar.gz.part000
tracetriage_release_package_full_reports.tar.gz.part001
...
```

Contains:

```text
release_package_full/reports/
```

The reports archive is split into parts to stay below Harvard Dataverse's
per-file upload limit.

```text
checksums_sha256.txt
```

SHA-256 checksums for all uploaded archives and archive parts.

## Restore Commands

Download all files into one directory, then run:

```bash
mkdir -p tracetriage_artifact_2026
tar -xzf tracetriage_docs_scripts_metadata.tar.gz -C tracetriage_artifact_2026
tar -xzf tracetriage_release_package_full_data.tar.gz -C tracetriage_artifact_2026
cat tracetriage_release_package_full_logs.tar.gz.part* | tar -xzf - -C tracetriage_artifact_2026
cat tracetriage_release_package_full_reports.tar.gz.part* | tar -xzf - -C tracetriage_artifact_2026
```

Verify checksums before extraction:

```bash
sha256sum -c checksums_sha256.txt
```

After extraction, the restored directory should contain:

```text
tracetriage_artifact_2026/
  README.md
  SUBMISSION_PACKAGE_GUIDE.md
  NEURIPS_2026_DATASET_SUBMISSION_CHECKLIST.md
  metadata/
  requirements.txt
  reports/
  release_package_full/
  scripts/
  submitready_workflows/
```

## Verify The Restored Dataset

From the restored artifact root:

```bash
python3 scripts/verify_release_package.py \
  --package-root release_package_full \
  --write-report reports/release_package_full_verification.json \
  --report-package-root release_package_full
```

Expected verified status:

```text
dataset_count = 10
total_rows = 81041
train = 64931
val = 8081
test = 8029
issues_count = 0
```
