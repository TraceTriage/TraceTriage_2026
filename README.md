# TraceTriage Code Submission

This repository contains reviewer-facing code for verifying the TraceTriage
dataset artifact and reproducing smoke-test baselines. Dataset payloads are
distributed separately and are selected with `PACKAGE_ROOT`.

## Quick Start

1. Download the reviewer sample package.
2. Set `PACKAGE_ROOT` to the restored package directory.
3. Run:

```bash
export PACKAGE_ROOT=/path/to/TraceTriage_2026_light
cd submitready_workflows
bash scripts/run_all_submitready.sh
```

The default reviewer path uses only the Python standard library and verifies
dataset consistency, privacy sanitization, and split counts. Optional XGB,
Qwen, and LLM API experiments are listed below and are not required for the
default smoke workflow.

## Dataset URLs

For a Kaggle-based submission, host the complete dataset and the reviewer sample
as two Kaggle datasets or as clearly separated folders on Kaggle:

```text
Full dataset URL:
https://www.kaggle.com/datasets/tracetriage/tracetriage-2026-full

Reviewer sample URL:
https://www.kaggle.com/datasets/tracetriage/tracetriage-2026-light
```

OpenReview field mapping:

```text
OpenReview Dataset URL: full TraceTriage dataset.
OpenReview Dataset Large URL / reviewer sample URL: compact reviewer sample
package, provided for inspection and smoke tests because the full dataset is
large.
OpenReview Code URL: this code repository.
```

The full dataset restores to a directory with this structure:

```text
TraceTriage/
  data/
  logs/
  reports/
  checksums/
  FULL_LOG_REPORT_PACKAGE_README.md
```

The reviewer sample restores to:

```text
TraceTriage_2026_light/
  data/
  logs/
  reports/
  checksums/
  README.md
  LOG_REPORT_SAMPLE_README.md
  SANITIZED_EQUIVALENCE_README.md
```

If the hosting platform restores the package under a different local directory
name, set `PACKAGE_ROOT` to the directory that directly contains `data/`. For
the full dataset, use `REQUIRE_MATERIALIZED_LOGS=1` to verify that every CSV log
reference resolves to a file under `logs/openroad/`. The reviewer sample
intentionally materializes only a small log/RPT subset, so it is validated
without `REQUIRE_MATERIALIZED_LOGS=1`.

## Dataset Packages

Two dataset packages are supported:

- Full package: complete sanitized data plus full logs/reports. Use this as the
  OpenReview `Dataset URL`.
- Compact reviewer sample: complete sanitized CSV data for all 10 datasets and
  all train/val/test rows, plus a small `sky130hd_jpeg_encoder` log/RPT sample
  for log-aware LLM API demonstration. Use this as the reviewer sample URL in
  the OpenReview dataset fields.

The compact package keeps all 81,041 prefix rows and all splits. It does not
subsample the CSV data. It only omits most raw logs/reports to stay small; the
included `sky130hd_jpeg_encoder` sample lets reviewers verify that LLM API
prompts can include real OpenROAD log text.

Baseline and Qwen experiments in the paper use structured CSV fields only. They
do not use raw logs or RPT files as prompt input.

## What Is Included

- `submitready_workflows/`: reviewer-safe verification and smoke-test entry points.
- `requirements.txt`: reviewer-safe workflow requirements.
- `RESULTS_SUMMARY.md`: paper-facing result summary and reproduction commands.
- `LICENSE`: MIT license for the code package.
- `scripts/verify_release_package.py`: consistency/privacy verifier.
- `scripts/experiments/`: reviewer-facing baseline, Qwen, and LLM API experiment scripts.

## Restored Dataset Layout

After downloading from Kaggle or another hosting platform, keep each dataset
package as a directory with this layout:

```text
<dataset-package>/
  data/
    <platform_design>/track1_strict/track1_prefix_manifest.csv
    <platform_design>/track1_strict/splits/{train,val,test}.csv
    summary_all.json
  logs/openroad/
  reports/openroad/
  checksums/
```

The code does not require the dataset package to live inside this repository.
Point the workflow at the restored full package or reviewer sample with
`PACKAGE_ROOT`:

```bash
export PACKAGE_ROOT=/path/to/TraceTriage
```

For a Kaggle submission with separate full and sample pages, use the full
package page as `Dataset URL` and the compact sample page as
`Dataset Large URL` / reviewer sample URL. The full and sample dataset pages
cross-reference each other and document that the sample is derived from the
full package for reviewer inspection.

## Reviewer-Safe Commands

Set `PACKAGE_ROOT` to the restored dataset package:

```bash
export PACKAGE_ROOT=/path/to/TraceTriage_2026_light
```

Verify the dataset and run the standard-library smoke baseline:

```bash
cd submitready_workflows
bash scripts/run_all_submitready.sh
```

Inspect commands without executing them:

```bash
cd submitready_workflows
bash scripts/run_all_submitready.sh --dry-run
```

Verify only:

```bash
python3 scripts/verify_release_package.py \
  --package-root "$PACKAGE_ROOT" \
  --write-report reports/release_package_verification.json \
  --report-package-root "$PACKAGE_ROOT"
```

If you are validating a package that should materialize every referenced log
file, add `--require-materialized-logs`. Do not use that option for the compact
example package, which intentionally materializes only a small log/RPT sample.

Run optional XGB baselines:

```bash
cd submitready_workflows
BASELINE_MODE=single_xgb bash scripts/run_baselines_pipeline.sh
BASELINE_MODE=lodo_xgb bash scripts/run_baselines_pipeline.sh
BASELINE_MODE=crossnode_xgb bash scripts/run_baselines_pipeline.sh
```

Run optional Qwen experiments. Qwen requires local model dependencies and model
weights/cache:

```bash
cd submitready_workflows
RUN_QWEN=1 MODE=zeroshot bash scripts/run_all_submitready.sh
```

Run the log-aware LLM API example on the compact `sky130hd_jpeg_encoder` log
sample. This optional step is not required for artifact verification; it calls
an external provider and defaults to `MAX_SAMPLES=5`.

```bash
cd submitready_workflows
RUN_LLM_API=1 PROVIDER_KEY="<provider_key>" bash scripts/run_all_submitready.sh
```

For the full log/report package, use the same commands with:

```bash
export PACKAGE_ROOT=/path/to/TraceTriage
```

The LLM API wrapper remains conservative by default and still targets
`sky130hd_jpeg_encoder` with a small sample count. To run over more datasets,
override `DATASET_GLOB`, `MAX_SAMPLES`, and API settings explicitly.

## Results And Code Completeness

See `RESULTS_SUMMARY.md` for the main results table, supplementary baseline
table, Hosted LLM Prompting summary, reproduction commands, and pretrained
model/checkpoint policy.

The default reviewer path uses only the Python standard library. Optional full
classical baselines require `scikit-learn`, `xgboost`, and `numpy`. Optional
Qwen experiments require `torch`, `transformers`, `datasets`, `accelerate`, and
`peft`, plus reviewer-provided model weights/cache.

## NeurIPS 2026 dataset submission
Submission helper files are included for the NeurIPS 2026 Evaluations & Datasets dataset-hosting workflow:

- `NEURIPS_2026_DATASET_SUBMISSION_CHECKLIST.md`: upload and OpenReview checklist.
- `metadata/tracetriage_2026_full_croissant.json`: Croissant metadata for the full dataset.
- `metadata/tracetriage_2026_light_croissant.json`: Croissant metadata for the reviewer sample.
- `metadata/responsible_ai_metadata.md`: Responsible AI metadata for the dataset release.

The Croissant files are prepared for anonymous review and match the hosted
dataset packages. A DOI is not required for anonymous review; if the hosting
platform later assigns one, it can be added in the camera-ready metadata without
changing the reviewed splits, labels, or checksums.

## Expected Dataset Counts

- Dataset count: `10`
- Total prefix rows: `81,041`
- Split file counts: `train=64,645`, `val=8,132`, `test=8,264`

The experiment scripts and verifier use `splits/{train,val,test}.csv` as the
authoritative split files. These counts match the paper, the hosted dataset
package, and the verifier report for this code submission.

## Privacy policy
- `prefix_log` and `prefix_log_path` are rewritten to package-relative paths under `logs/openroad/...`.
- In the compact example package, only a small `sky130hd_jpeg_encoder` log/RPT
  sample is materialized under `logs/openroad/` and `reports/openroad/`.
- In the full log/report package, all CSV `logs/openroad/...` references are
  materialized.
- `history_csv` and `task_dir` are blanked.
- Do not publish unsanitized artifacts containing personal absolute paths, private source paths, API keys, API endpoints, or response identifiers.
