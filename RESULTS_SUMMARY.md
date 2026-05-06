# TraceTriage Results Summary

This file summarizes the main reviewer-facing experiment results included in
the TraceTriage artifact documentation. Metrics are macro-averaged over the
packaged Track-1 datasets unless noted otherwise.

Hosted datasets:

```text
Full dataset: https://www.kaggle.com/datasets/tracetriage/tracetriage-2026-full
Reviewer sample: https://www.kaggle.com/datasets/tracetriage/tracetriage-2026-light
```

Primary metrics:

- `Accuracy`: STOP/CONTINUE classification accuracy.
- `Fail recall`: fraction of failing runs stopped.
- `False-stop`: fraction of successful runs incorrectly stopped.
- `Net saved`: average weighted net saved seconds after inference cost.
- `Headroom`: ratio of net saved seconds to the oracle stop policy.

## Main Results

These Qwen results use the corrected split CSV files for train, validation, and
test. They no longer split validation examples out of the training CSV. The
source result table is
`draft/baseline_qwen/tables/all_results_mean_std.csv` in the working artifact
archive.

| Experiment | Model | Seeds | Accuracy | Fail recall | False-stop | Net saved | Headroom |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Single-dataset fine-tuning | Qwen2.5-0.5B-Instruct | 3 | 0.9938 +/- 0.0006 | 0.9811 +/- 0.0023 | 0.0005 +/- 0.0004 | 68.70 +/- 0.30 | 0.5849 +/- 0.0023 |
| Leave-one-design-out fine-tuning | Qwen2.5-0.5B-Instruct | 3 | 0.9940 +/- 0.0004 | 0.9523 +/- 0.0528 | 0.0003 +/- 0.0006 | 68.87 +/- 0.04 | 0.5871 +/- 0.0005 |
| Cross-node/LODO fine-tuning | Qwen2.5-0.5B-Instruct | 3 | 0.9938 +/- 0.0009 | 0.9520 +/- 0.0525 | 0.0004 +/- 0.0006 | 68.78 +/- 0.17 | 0.5854 +/- 0.0018 |
| Cross-node baseline | XGBoost | 3 | 0.7142 +/- 0.0001 | 0.4992 +/- 0.0000 | 0.0003 +/- 0.0003 | 24.24 +/- 0.20 | 0.3960 +/- 0.0014 |
| Cross-node baseline | HistGradientBoosting | 3 | 0.9922 +/- 0.0005 | 0.9496 +/- 0.0575 | 0.0027 +/- 0.0037 | 61.22 +/- 13.26 | 0.5768 +/- 0.0194 |
| Cross-node baseline | Logistic regression | 3 | 0.8100 +/- 0.0001 | 0.3667 +/- 0.0002 | 0.0175 +/- 0.0005 | 20.40 +/- 0.01 | 0.1894 +/- 0.0013 |
| Zero-shot prompting | Qwen2.5-0.5B-Instruct | 0 | 0.4567 | 0.0482 | 0.0063 | 0.14 | 0.0054 |

## Hosted LLM Prompting

Hosted LLM Prompting is the optional API-based log-aware prompting experiment.
It uses the packaged CSV fields and materialized log excerpts through
`scripts/experiments/run_llm_api_only.py`. Raw API call logs are not part of the
reviewer code package because they can contain provider endpoint metadata and
response identifiers; the public runner redacts response metadata in generated
artifacts.

The following anonymized aggregate values summarize strong-prompt test runs over
10 datasets:

| Hosted model setting | Datasets | Accuracy | Fail recall | False-stop |
| --- | ---: | ---: | ---: | ---: |
| GPT-style high-reasoning hosted model | 10 | 0.8420 | 0.8076 | 0.1382 |
| Claude-style hosted model | 10 | 0.8821 | 0.7339 | 0.0111 |
| DeepSeek-style hosted model | 10 | 0.8176 | 0.8073 | 0.1766 |

These API experiments are optional. Reviewer-safe smoke reproduction does not
call any external API.

## Supplementary Classical Baselines

The following single-dataset and LODO classical baselines are included as
supplementary context. They were generated before the final Qwen split-file
reruns and should be treated as sanity-check baselines rather than the primary
Qwen comparison table above.

| Experiment | Model | Accuracy | Fail recall | False-stop | Net saved | Headroom |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| Single-dataset baseline | XGBoost | 0.9938 | 0.9866 | 0.0011 | 308.79 | 0.8623 |
| Single-dataset baseline | HistGradientBoosting | 0.9966 | 0.9938 | 0.0017 | 114.95 | 0.7531 |
| Single-dataset baseline | Logistic regression | 0.9819 | 0.9800 | 0.0250 | 83.27 | 0.5315 |
| LODO baseline | XGBoost | 0.9598 | 0.8747 | 0.0018 | 241.97 | 0.6560 |
| LODO baseline | HistGradientBoosting | 0.9892 | 0.9849 | 0.0012 | 69.33 | 0.6280 |
| LODO baseline | Logistic regression | 0.8610 | 0.8737 | 0.0235 | 72.18 | 0.3751 |

## Reproduction Commands

Reviewer-safe verification and smoke baseline:

```bash
cd submitready_workflows
PACKAGE_ROOT=/path/to/flowsage_pure_dataset_with_init_rpt_skyjpeg_logsample_20260506 \
  bash scripts/run_all_submitready.sh
```

Full package verification:

```bash
cd submitready_workflows
PACKAGE_ROOT=/path/to/flowsage_pure_dataset_with_init_rpt_full_logs_reports_20260506 \
  REQUIRE_MATERIALIZED_LOGS=1 \
  bash scripts/run_dataset_pipeline.sh
```

Classical baselines:

```bash
cd submitready_workflows
PACKAGE_ROOT=/path/to/dataset_package BASELINE_MODE=single_xgb bash scripts/run_baselines_pipeline.sh
PACKAGE_ROOT=/path/to/dataset_package BASELINE_MODE=lodo_xgb bash scripts/run_baselines_pipeline.sh
PACKAGE_ROOT=/path/to/dataset_package BASELINE_MODE=crossnode_xgb bash scripts/run_baselines_pipeline.sh
```

Qwen experiments require local model dependencies and reviewer-provided model
weights/cache:

```bash
cd submitready_workflows
PACKAGE_ROOT=/path/to/dataset_package RUN_QWEN=1 MODE=zeroshot bash scripts/run_all_submitready.sh
```

Hosted LLM Prompting requires a provider key:

```bash
cd submitready_workflows
PACKAGE_ROOT=/path/to/flowsage_pure_dataset_with_init_rpt_skyjpeg_logsample_20260506 \
  RUN_LLM_API=1 PROVIDER=openai MODEL="<model>" PROVIDER_KEY="<provider_key>" \
  bash scripts/run_all_submitready.sh
```

## Pretrained Models

No task-specific pretrained or fine-tuned checkpoint is released in this
double-blind code package. The provided scripts reproduce fine-tuning and
evaluation from the hosted TraceTriage dataset. Local Qwen runs require
reviewer-provided access to the base model weights/cache.
