# Example Commands

Run the reviewer-safe default workflow:
```bash
cd submitready_workflows
bash scripts/run_all_submitready.sh
```

Inspect commands without executing them:
```bash
bash scripts/run_all_submitready.sh --dry-run
```

Run only package verification:
```bash
bash scripts/run_dataset_pipeline.sh
```

Run only the standard-library smoke baseline:
```bash
TARGET_DATASET=asap7_gcd MAX_ROWS_PER_SPLIT=50 bash scripts/run_baselines_pipeline.sh
```

Optional full-source experiments:
```bash
BASELINE_MODE=single_xgb bash scripts/run_baselines_pipeline.sh
BASELINE_MODE=lodo_xgb bash scripts/run_baselines_pipeline.sh
BASELINE_MODE=crossnode_xgb bash scripts/run_baselines_pipeline.sh

RUN_QWEN=1 MODE=zeroshot bash scripts/run_all_submitready.sh
RUN_LLM_API=1 PROVIDER_KEY="<provider_key>" MAX_SAMPLES=10 bash scripts/run_all_submitready.sh
```
