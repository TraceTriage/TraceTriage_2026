# NeurIPS 2026 Dataset Submission Checklist

This checklist is for submitting the TraceTriage dataset artifact to the
NeurIPS 2026 Evaluations & Datasets track.

## Current Local Artifact

Submission artifact directory:

```text
tracetriage_artifact_2026/
```

Primary dataset payload:

```text
release_package_full/
```

Reviewer workflow:

```text
submitready_workflows/
```

Detailed package guide:

```text
SUBMISSION_PACKAGE_GUIDE.md
```

## Verified Local Status

The current full package verification report is:

```text
reports/release_package_full_verification.json
```

Verified values:

```text
dataset_count = 10
total_rows = 81041
train = 64645
val = 8132
test = 8264
issues_count = 0
```

Approximate local size:

```text
tracetriage_artifact_2026 = 117G
release_package_full/data = 118M
release_package_full/logs = 3.6G
release_package_full/reports = 111G
```

File count inside `release_package_full`:

```text
328804 files
```

## NeurIPS Requirements To Satisfy

NeurIPS 2026 requires dataset submissions to provide:

```text
1. A dataset URL accessible to reviewers.
2. A validated Croissant metadata file.
3. Core Croissant metadata.
4. Minimal Responsible AI metadata in Croissant.
5. Public availability by the camera-ready deadline if accepted.
```

## Hosting Choice For This Submission

Chosen hosting platform for this submission: Kaggle.

```text
Full dataset URL: https://www.kaggle.com/datasets/tracetriage/tracetriage-2026-full
Reviewer sample URL: https://www.kaggle.com/datasets/tracetriage/tracetriage-2026-light
```

Alternative packaging notes for Harvard Dataverse are retained below for
archival/re-hosting. Hugging Face remains a feasible re-hosting option for a
future public mirror, but it is not the selected anonymous-review hosting path.

For the Kaggle-hosted artifact, include:

```text
README.md
SUBMISSION_PACKAGE_GUIDE.md
NEURIPS_2026_DATASET_SUBMISSION_CHECKLIST.md
metadata/
release_package_full/
submitready_workflows/
scripts/
requirements.txt
reports/release_package_full_verification.json
```

If re-hosting outside Kaggle and upload performance is poor because of many
report files, package `release_package_full/reports/` into split archives while
preserving a clear manifest. If doing so, update Croissant `distribution` and
the README before submission.

## Harvard Dataverse Upload Helper

Package-local helper scripts are available:

```text
scripts/dataverse/package_for_dataverse.sh
scripts/dataverse/upload_to_dataverse.sh
scripts/dataverse/README.md
```

The packaging script creates Dataverse-friendly archives under
`dataverse_upload/`, with split files below the 2.5GB per-file limit:

```bash
bash scripts/dataverse/package_for_dataverse.sh
```

The upload script expects a draft Dataverse dataset and a local API token:

```bash
export DATAVERSE_API_TOKEN="<token>"
export DATASET_PID="<draft dataset persistent id, if available>"
bash scripts/dataverse/upload_to_dataverse.sh
```

Do not commit or upload your API token. Keep the Dataverse dataset as draft
until checksums, metadata, Croissant, and reviewer access are confirmed.

## OpenReview Submission Values

Use these reviewer-facing values for the current hosted packages:

```text
DATASET_URL = https://www.kaggle.com/datasets/tracetriage/tracetriage-2026-full
DATASET_LARGE_URL / REVIEWER_SAMPLE_URL = https://www.kaggle.com/datasets/tracetriage/tracetriage-2026-light
DATASET_DOI = not required for anonymous review; add later if assigned
LICENSE_URL = https://creativecommons.org/licenses/by-sa/4.0/
HOSTING_PLATFORM = Kaggle
```

The reviewer-facing metadata files are:

```text
metadata/tracetriage_2026_full_croissant.json
metadata/tracetriage_2026_light_croissant.json
metadata/responsible_ai_metadata.md
README.md
SUBMISSION_PACKAGE_GUIDE.md
```

## Croissant Workflow

1. Upload the dataset artifact to the chosen hosting platform.
2. Use the prepared full and light Croissant metadata files, or download the
   platform-generated Croissant file if available.
3. Confirm the Responsible AI fields from:

```text
metadata/responsible_ai_metadata.md
```

4. Validate the final Croissant JSON using the NeurIPS-linked Croissant
   validator.
5. Upload the validated Croissant metadata to OpenReview.
6. Put the reviewer-accessible dataset URL in the OpenReview submission.

## Files Added For Submission Preparation

```text
metadata/tracetriage_2026_full_croissant.json
metadata/tracetriage_2026_light_croissant.json
metadata/responsible_ai_metadata.md
NEURIPS_2026_DATASET_SUBMISSION_CHECKLIST.md
```

The Croissant files in this package are prepared for anonymous review and match
the hosted full and light packages. If the hosting platform later assigns a DOI,
add it in the camera-ready metadata without changing reviewed splits, labels, or
checksums.

## Final Local Sanity Commands

From the artifact root:

```bash
python3 scripts/verify_release_package.py \
  --package-root release_package_full \
  --write-report reports/release_package_verification.json \
  --report-package-root release_package_full
```

From the workflow directory:

```bash
cd submitready_workflows
bash scripts/run_all_submitready.sh --dry-run
bash scripts/run_all_submitready.sh
```

Before uploading, scan for old or private names, local paths, or real keys:

```bash
rg -n 'release candidate|private source|HOME_PATH_PLACEHOLDER|SECRET_KEY_PATTERN' .
```

Expected result: no private paths, private source labels, or real keys.
