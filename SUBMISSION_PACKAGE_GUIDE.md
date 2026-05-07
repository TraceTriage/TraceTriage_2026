# TraceTriage Submission Package Guide

This document describes the reviewer-facing contents of
`tracetriage_artifact_2026`.

The package is intended to be self-contained for dataset inspection,
dataset verification, lightweight baseline reproduction, and optional
full baseline/Qwen/LLM API experiments. It is not intended to expose the
private source tree, local conda paths, raw unsanitized build directories,
API keys, API endpoints, or response identifiers.

## Package Scope

Use this directory as the submission root:

```bash
tracetriage_artifact_2026
```

The reviewer-facing path is:

```bash
release_package_full/
```

This contains the full sanitized dataset. The workflow entry points are:

```bash
submitready_workflows/
scripts/experiments/
```

## Included Data

The full package contains 10 datasets:

```text
asap7_aes_cipher_top
asap7_gcd
asap7_ibex_core
asap7_jpeg_encoder
asap7_picorv32
sky130hd_aes_cipher_top
sky130hd_gcd
sky130hd_ibex_core
sky130hd_jpeg_encoder
sky130hd_picorv32
```

Each dataset has a Track-1 strict directory:

```text
release_package_full/data/<dataset_name>/track1_strict/
```

The expected files are:

```text
track1_prefix_manifest.csv
splits/train.csv
splits/val.csv
splits/test.csv
```

The manifest is the authoritative index. The split files are rebuilt from
the manifest-level `split` column so that split membership matches the row
labels exactly.

## Verified Counts

The current full package verification report is:

```text
reports/release_package_full_verification.json
```

Verified status:

```text
dataset_count = 10
total_rows = 81041
train = 64645
val = 8132
test = 8264
issues_count = 0
```

Verification digests:

```text
aggregate_digest_manifest_and_splits_sha256_of_file_sha256 =
86a90f6996e83ada8375ded85c4bfc6e3cb99bfd490170da7a34fb5302791388

aggregate_digest_manifest_and_splits_sha256_raw_concat =
3d56b5606264585e1d572cfccb9712f9dcecb3bdf4f5679a27683c7eda7beae5
```

## Sanitized Logs And Reports

The package includes materialized, sanitized OpenROAD logs and reports:

```text
release_package_full/logs/openroad/
release_package_full/reports/openroad/
```

Manifest log references use package-relative paths under
`logs/openroad/...`. Private absolute paths are not required to read the
dataset.

The following fields are intentionally sanitized:

```text
history_csv
task_dir
```

They are blanked in the release manifest because they may point to internal
source-side locations. The packaged log/report files are the reviewer-facing
artifacts.

## Default Reviewer Workflow

The default workflow verifies the selected package and runs a small standard-library baseline smoke test. For reviewers, we recommend using the compact sample package first; the same command works with the full package by changing PACKAGE_ROOT.

```bash
export PACKAGE_ROOT=/path/to/TraceTriage_2026_light
cd submitready_workflows
bash scripts/run_all_submitready.sh
```

Dry run:

```bash
export PACKAGE_ROOT=/path/to/TraceTriage_2026_light
cd submitready_workflows
bash scripts/run_all_submitready.sh --dry-run
```

The default workflow runs:

```text
scripts/run_dataset_pipeline.sh
scripts/run_baselines_pipeline.sh
scripts/sanitize_smoke_outputs.py
```

By default, Qwen and LLM API experiments are skipped unless explicitly
enabled.

## Dataset Verification Only

From the package root:

```bash
export PACKAGE_ROOT=/path/to/TraceTriage
python3 scripts/verify_release_package.py \
  --package-root "$PACKAGE_ROOT" \
  --write-report reports/release_package_verification.json \
  --report-package-root "$PACKAGE_ROOT"
```

The verifier checks:

```text
expected dataset names
manifest presence
split file presence
manifest/split row consistency
global train/val/test counts
package-relative log paths
absence of absolute path leaks in manifest log fields
presence of materialized referenced logs
```

## Baseline Scripts

The package has two baseline layers.

The default reviewer-safe baseline is:

```text
submitready_workflows/scripts/run_stdlib_baseline_smoke.py
```

It uses only the Python standard library and is meant as a fast smoke
reproduction path.

Optional full XGB baseline runners are included under:

```text
scripts/experiments/run_xgb_sequential_track1.py
scripts/experiments/run_lodo_xgb_track1.py
scripts/experiments/run_cross_node_xgb_track1.py
scripts/experiments/run_track1_baselines.py
```

Run them through the wrapper:

```bash
cd submitready_workflows
BASELINE_MODE=single_xgb bash scripts/run_baselines_pipeline.sh
BASELINE_MODE=lodo_xgb bash scripts/run_baselines_pipeline.sh
BASELINE_MODE=crossnode_xgb bash scripts/run_baselines_pipeline.sh
```

Useful environment variables:

```text
BASELINE_MODE        stdlib_smoke, single_xgb, lodo_xgb, crossnode_xgb
DATASET_GLOB         default: "$PACKAGE_ROOT"/data/*
LABEL_FIELD          default: strict_success
SUPERVISED_MODEL     default: auto
SOURCE_PLATFORM      default: asap7
TARGET_PLATFORM      default: sky130hd
OUT_ROOT             optional output directory override
PY_BIN               optional Python executable override
```

The optional full baselines require their normal Python ML dependencies,
such as scikit-learn, xgboost, and numpy.

## Qwen Scripts

Qwen experiment scripts are included under:

```text
scripts/experiments/run_qwen_zeroshot_local.py
scripts/experiments/run_qwen_zeroshot_local_sequential.py
scripts/experiments/run_single_qwen_track1.py
scripts/experiments/run_lodo_qwen_track1.py
scripts/experiments/run_cross_node_qwen_track1.py
scripts/experiments/train_small_llm_track1.py
scripts/experiments/train_small_llm_track1_lora.py
scripts/experiments/eval_finetuned_track1.py
```

The package-local copies are aligned with the current source-side Qwen
logic. For `run_single_qwen_track1.py`, `run_lodo_qwen_track1.py`, and
`run_cross_node_qwen_track1.py`, the only intentional difference from the
private source copy is the default `--python-bin` value: the package uses
`sys.executable` instead of a local conda absolute path.

Run optional Qwen experiments through the wrapper:

```bash
cd submitready_workflows
RUN_QWEN=1 MODE=zeroshot bash scripts/run_all_submitready.sh
RUN_QWEN=1 MODE=single bash scripts/run_all_submitready.sh
RUN_QWEN=1 MODE=lodo bash scripts/run_all_submitready.sh
RUN_QWEN=1 MODE=crossnode bash scripts/run_all_submitready.sh
```

Useful environment variables:

```text
MODE                  zeroshot, single, lodo, crossnode, all
MODEL_NAME            default: Qwen/Qwen2.5-0.5B-Instruct
DATASET_GLOB          default: "$PACKAGE_ROOT"/data/*
LABEL_FIELD           default: strict_success
MAX_LEN               default: 1536
EPOCHS                default: 1.0
LR                    default: 2e-5
BATCH_SIZE            default: 1
GRAD_ACCUM            default: 16
SEED                  default: 42
MAX_FSR               default: 0.10
LAMBDA_FALSE_STOP     default: 1.0
OUT_ROOT              optional output directory override
PY_BIN                optional Python executable override
```

Qwen runs require model dependencies and model access, typically torch,
transformers, datasets, accelerate, and optionally peft. They may require a
GPU depending on model size and run mode.

## LLM API Scripts

The package-local API runner is:

```text
scripts/experiments/run_llm_api_only.py
```

Run it through the wrapper:

```bash
cd submitready_workflows
RUN_LLM_API=1 PROVIDER_KEY="<provider_key>" MAX_SAMPLES=10 bash scripts/run_all_submitready.sh
```

This step is optional and is not required for artifact verification.

Useful environment variables:

```text
PROVIDER              default: openai
MODEL                 default: gpt-5.5
PROVIDER_KEY          required for real API calls
API_BASE              optional provider base URL override
PROMPT_STYLE          default: strong
LOG_STYLE             default: enhanced
SPLIT                 default: test
MAX_SAMPLES           default: 0, meaning full split
SEED                  default: 42
LAMBDA_FALSE_STOP     default: 1.0
OUT_ROOT              optional output directory override
PY_BIN                optional Python executable override
```

The wrapper also accepts `API_KEY` as a compatibility fallback, but
`PROVIDER_KEY` is preferred in docs and examples.

API outputs are sanitized by package-local logic so endpoint, API base, and
response identifiers are redacted in reviewer-facing metadata.

## Requirements

The base reviewer-safe workflow requires only Python 3.9+.

Optional experiments require additional packages:

```text
Full XGB baselines:
scikit-learn
xgboost
numpy

Qwen:
torch
transformers
datasets
accelerate
peft

LLM API:
provider SDK or HTTP dependencies used by the runner environment
network/API access
provider key supplied at runtime
```

See also:

```text
requirements.txt
requirements/neurips_edb_requirements_2026.md
```

## What Not To Submit As Source

The package may contain internal helper files for rebuilding or checking
release artifacts, but reviewer reproduction should not depend on private
source paths.

Do not publish or require:

```text
private source repository paths
local conda environment paths
unsanitized OpenROAD working directories
API keys
API endpoints
raw API response identifiers
old local launcher scripts containing personal paths
```

The reviewer-facing workflow should start from this package root and use
only package-relative paths by default.

## Recommended Reviewer Entry Points

For a minimal review:

```bash
export PACKAGE_ROOT=/path/to/TraceTriage_2026_light
cd submitready_workflows
bash scripts/run_all_submitready.sh --dry-run
bash scripts/run_all_submitready.sh
```

For data verification only:

```bash
export PACKAGE_ROOT=/path/to/TraceTriage_2026_light
python3 scripts/verify_release_package.py \
  --package-root "$PACKAGE_ROOT" \
  --write-report reports/release_package_verification.json \
  --report-package-root "$PACKAGE_ROOT"
```

For optional full baselines:

```bash
cd submitready_workflows
BASELINE_MODE=single_xgb bash scripts/run_baselines_pipeline.sh
BASELINE_MODE=lodo_xgb bash scripts/run_baselines_pipeline.sh
BASELINE_MODE=crossnode_xgb bash scripts/run_baselines_pipeline.sh
```

For optional Qwen:

```bash
cd submitready_workflows
RUN_QWEN=1 MODE=zeroshot bash scripts/run_all_submitready.sh
```

For optional API:

```bash
cd submitready_workflows
RUN_LLM_API=1 PROVIDER_KEY="<provider_key>" MAX_SAMPLES=10 bash scripts/run_all_submitready.sh
```

This step is optional and is not required for artifact verification.

## Current Packaging Notes

This package is suitable as a combined dataset and reproduction-script
submission artifact:

```text
dataset: release_package_full/data
materialized sanitized logs: release_package_full/logs
materialized sanitized reports: release_package_full/reports
verification: scripts/verify_release_package.py
default workflow: submitready_workflows/scripts/run_all_submitready.sh
full experiment scripts: scripts/experiments
```

The default path is intentionally lightweight and reviewer-safe. Full Qwen
and API experiments are present but opt-in because they require external
model/API resources.
