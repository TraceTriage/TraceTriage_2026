# Reviewer-Safe Workflows

This folder contains double-blind reviewer entry points for the sanitized TraceTriage submission artifact.

The default workflow is intentionally conservative:
- reads only files inside this submission artifact directory
- verifies `release_package_full`
- runs a small standard-library baseline smoke test on `asap7_gcd`
- redacts local paths and API metadata from generated JSON/JSONL outputs
- does not call external APIs
- does not require Qwen weights, CUDA, or network access

## Layout
- `scripts/run_all_submitready.sh`: reviewer-safe default entry point
- `scripts/run_dataset_pipeline.sh`: verifies the existing package
- `scripts/run_baselines_pipeline.sh`: standard-library smoke baseline by default; optional full XGB baselines
- `scripts/run_qwen_pipeline.sh`: optional Qwen experiment using package-local scripts
- `scripts/run_llm_api_pipeline.sh`: optional API experiment using package-local script
- `scripts/sanitize_smoke_outputs.py`: output redaction helper
- `runs/`: generated outputs

## Quick Start
```bash
cd submitready_workflows
bash scripts/run_all_submitready.sh
```

Dry run:
```bash
bash scripts/run_all_submitready.sh --dry-run
```

The default command should complete with only Python standard-library dependencies.

## Optional Experiments
Full XGB, Qwen, and API experiments are not required for reviewer smoke reproduction. They use the sanitized package data under `release_package_full`; Qwen requires model dependencies, and API experiments require a provider key.

```bash
BASELINE_MODE=single_xgb bash scripts/run_baselines_pipeline.sh
BASELINE_MODE=lodo_xgb bash scripts/run_baselines_pipeline.sh
BASELINE_MODE=crossnode_xgb bash scripts/run_baselines_pipeline.sh

RUN_QWEN=1 MODE=zeroshot bash scripts/run_all_submitready.sh
RUN_LLM_API=1 PROVIDER_KEY="<provider_key>" MAX_SAMPLES=10 bash scripts/run_all_submitready.sh
```

Do not include private API keys, endpoint identifiers, personal paths, or unsanitized logs in submitted outputs.
