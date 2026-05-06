# TraceTriage Code Submission

This repository contains reviewer-facing code and documentation for the
TraceTriage NeurIPS 2026 Evaluations and Datasets submission.

## Scope

The large dataset payload is hosted separately through the Dataset URL field
in OpenReview. This code package contains:

- dataset verification scripts
- baseline experiment scripts
- local Qwen experiment scripts
- API LLM experiment scripts
- reviewer smoke-workflow wrappers
- Croissant and Responsible AI metadata drafts
- submission and packaging documentation

The code assumes that a hosted dataset artifact has been restored and selected
with `PACKAGE_ROOT=/path/to/dataset_package`. If `data/` exists at the
repository root, the workflow can also run in-place without setting
`PACKAGE_ROOT`.

For Kaggle hosting with separate pages, use the full dataset page as
OpenReview `Dataset URL` and the compact representative sample page as
`Dataset Large URL`. The code works with either restored directory by changing
only `PACKAGE_ROOT`.

Current hosted dataset URLs:

```text
Dataset URL:
https://www.kaggle.com/datasets/tracetriage/tracetriage-2026-full

Dataset Large URL:
https://www.kaggle.com/datasets/tracetriage/tracetriage-2026-light
```


## Dataset Placement

After downloading from Kaggle, set `PACKAGE_ROOT` to the directory that directly
contains `data/`. The expected package roots are:

```text
/path/to/flowsage_pure_dataset_with_init_rpt_full_logs_reports_20260506
/path/to/flowsage_pure_dataset_with_init_rpt_skyjpeg_logsample_20260506
```

For OpenReview, use the full Kaggle dataset page as `Dataset URL` and the
representative sample Kaggle page as `Dataset Large URL`. The sample page should
state that it was derived by selecting three `sky130hd_jpeg_encoder` OpenROAD
runs and materializing their corresponding logs and reports while preserving the
full CSV schema.

## Quick Commands

Dry run:

```bash
cd submitready_workflows
PACKAGE_ROOT=/path/to/dataset_package bash scripts/run_all_submitready.sh --dry-run
```

Verify a restored dataset package:

```bash
python3 scripts/verify_release_package.py \
  --package-root /path/to/dataset_package \
  --write-report reports/release_package_full_verification.json \
  --report-package-root /path/to/dataset_package
```

Run the reviewer smoke workflow after restoring the dataset package:

```bash
cd submitready_workflows
PACKAGE_ROOT=/path/to/dataset_package bash scripts/run_all_submitready.sh
```

For the compact reviewer sample, `RUN_LLM_API=1` runs a small log-aware API
example on materialized `sky130hd_jpeg_encoder` logs. Baseline and Qwen
experiments use structured CSV fields and do not require raw logs.

For the full log/report package, use the same code and set:

```bash
export PACKAGE_ROOT=/path/to/flowsage_pure_dataset_with_init_rpt_full_logs_reports_20260506
```

No code changes are required when switching between the compact example package
and the full package.

## Results And Checkpoints

`RESULTS_SUMMARY.md` provides the main result table, supplementary baselines,
Hosted LLM Prompting summary, and exact reviewer-facing reproduction commands.
No task-specific pretrained checkpoint is included in the double-blind code
package; Qwen experiments require reviewer-provided base model weights/cache.

## OpenReview Fields

Use the full Kaggle dataset page as `Dataset URL`:
`https://www.kaggle.com/datasets/tracetriage/tracetriage-2026-full`

Use the representative sample page as `Dataset Large URL`:
`https://www.kaggle.com/datasets/tracetriage/tracetriage-2026-light`

Use the anonymous repository page for this code package as `Code URL`. If the
same hosting page contains both data archives and this code package, the same
URL can be used for both fields, provided reviewers can access the scripts and
documentation without authentication.
