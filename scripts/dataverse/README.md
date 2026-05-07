# Harvard Dataverse Upload Helpers

These scripts prepare and upload the TraceTriage artifact to Harvard
Dataverse using the Dataverse Native API.

## 1. Create a draft dataset

Create a new draft dataset in Harvard Dataverse through the web UI. Fill the
title, authors, description, subject, keywords, license, and contact fields.

Keep the dataset as draft until the files and metadata are checked.

## 2. Package local files

From the artifact root:

```bash
bash scripts/dataverse/package_for_dataverse.sh
```

The script writes:

```text
dataverse_upload/
  checksums_sha256.txt
  tracetriage_docs_scripts_metadata.tar.gz
  tracetriage_release_package_full_data.tar.gz
  tracetriage_release_package_full_logs.tar.gz.part000 ...
  tracetriage_release_package_full_reports.tar.gz.part000 ...
```

Default split size is `2400M`, below the Harvard Dataverse 2.5GB per-file
limit. Override if needed:

```bash
PART_SIZE=2000M bash scripts/dataverse/package_for_dataverse.sh
```

## 3. Upload files

Set your API token in the shell, not in a file:

```bash
export DATAVERSE_API_TOKEN="<token>"
export DATASET_PID="<draft dataset persistent id, if available>"
bash scripts/dataverse/upload_to_dataverse.sh
```

Alternatively use a numeric dataset id:

```bash
export DATASET_ID="123456"
bash scripts/dataverse/upload_to_dataverse.sh
```

The script leaves the dataset as draft by default. Publish only after checking
the files and metadata:

```bash
PUBLISH=1 bash scripts/dataverse/upload_to_dataverse.sh
```

## 4. Final NeurIPS metadata

After upload, validate the reviewer-facing metadata:

```text
metadata/tracetriage_2026_full_croissant.json
metadata/tracetriage_2026_light_croissant.json
metadata/responsible_ai_metadata.md
NEURIPS_2026_DATASET_SUBMISSION_CHECKLIST.md
README.md
```

The prepared Croissant files already include the current hosted URLs and license
metadata for anonymous review. Download or export Harvard Dataverse Croissant
metadata if Dataverse is used instead of Kaggle, preserve the Responsible AI
fields, and validate the final Croissant JSON before uploading it to OpenReview.
