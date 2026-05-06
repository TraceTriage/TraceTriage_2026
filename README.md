# TraceTriage Code Submission

This repository contains the reviewer-facing code for the TraceTriage dataset
artifact. Dataset payloads are distributed separately and are selected with
`PACKAGE_ROOT=/path/to/dataset_package`.


## Recommended Kaggle Layout and OpenReview URLs

For a Kaggle-based submission, host the complete dataset and the reviewer sample
as two Kaggle datasets or as clearly separated folders on Kaggle:

```text
TraceTriage full dataset        -> OpenReview Dataset URL
TraceTriage reviewer sample     -> OpenReview Dataset Large URL
TraceTriage code repository     -> OpenReview Code URL
```

Current hosted dataset URLs:

```text
Dataset URL:
https://www.kaggle.com/datasets/tracetriage/tracetriage-2026-full

Dataset Large URL:
https://www.kaggle.com/datasets/tracetriage/tracetriage-2026-light
```

The full dataset should restore to a directory with this structure:

```text
flowsage_pure_dataset_with_init_rpt_full_logs_reports_20260506/
  data/
  logs/
  reports/
  checksums/
  FULL_LOG_REPORT_PACKAGE_README.md
```

The reviewer sample should restore to:

```text
flowsage_pure_dataset_with_init_rpt_skyjpeg_logsample_20260506/
  data/
  logs/
  reports/
  checksums/
  README.md
  LOG_REPORT_SAMPLE_README.md
  SANITIZED_EQUIVALENCE_README.md
```

If Kaggle flattens the files into a different local directory name, that is OK:
set `PACKAGE_ROOT` to the directory that directly contains `data/`. For the full
dataset, use `REQUIRE_MATERIALIZED_LOGS=1` to verify that every CSV log reference
resolves to a file under `logs/openroad/`. Do not use that option for the
reviewer sample, because it intentionally materializes only a small log/RPT
subset.

## Dataset Packages

Two dataset packages are supported:

- Full package: complete sanitized data plus full logs/reports. Use this as the
  OpenReview `Dataset URL`.
- Compact reviewer sample: complete sanitized CSV data for all 10 datasets and
  all train/val/test rows, plus a small `sky130hd_jpeg_encoder` log/RPT sample
  for log-aware LLM API demonstration. Use this as the OpenReview
  `Dataset Large URL` sample for datasets larger than 4GB.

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
export PACKAGE_ROOT=/path/to/flowsage_pure_dataset_with_init_rpt_full_logs_reports_20260506
```

For a Kaggle submission with separate full and sample pages, use the full
package page as `Dataset URL` and the compact sample page as
`Dataset Large URL`. Both pages should mention the other URL and explain that
the sample is derived from the full package for reviewer inspection.

## Reviewer-Safe Commands

Set `PACKAGE_ROOT` to the restored dataset package:

```bash
export PACKAGE_ROOT=/path/to/flowsage_pure_dataset_with_init_rpt_skyjpeg_logsample_20260506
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
  --write-report reports/release_package_full_verification.json \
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
sample. This calls an external provider and defaults to `MAX_SAMPLES=5`.

```bash
cd submitready_workflows
RUN_LLM_API=1 PROVIDER_KEY="<provider_key>" bash scripts/run_all_submitready.sh
```

For the full log/report package, use the same commands with:

```bash
export PACKAGE_ROOT=/path/to/flowsage_pure_dataset_with_init_rpt_full_logs_reports_20260506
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
- `metadata/tracetriage_croissant_template.json`: Croissant metadata template with TODO fields for the final hosted URL, DOI, license, contact, and archive checksum.
- `metadata/responsible_ai_metadata.md`: Responsible AI metadata draft to copy into the final validated Croissant file.

The Croissant file in this local package is a template. After uploading the artifact to the chosen hosting platform, fill the real URL/license/contact fields and validate the final Croissant JSON before submitting it to OpenReview.

## Expected Dataset Counts

- Dataset count: `10`
- Total rows: `81,041`
- Split file counts: `train=64,645`, `val=8,132`, `test=8,264`

The experiment scripts and verifier use `splits/{train,val,test}.csv` as the
authoritative split files.

## Privacy policy
- `prefix_log` and `prefix_log_path` are rewritten to package-relative paths under `logs/openroad/...`.
- In the compact example package, only a small `sky130hd_jpeg_encoder` log/RPT
  sample is materialized under `logs/openroad/` and `reports/openroad/`.
- In the full log/report package, all CSV `logs/openroad/...` references are
  materialized.
- `history_csv` and `task_dir` are blanked.
- Do not publish unsanitized artifacts containing personal absolute paths, private source paths, API keys, API endpoints, or response identifiers.
