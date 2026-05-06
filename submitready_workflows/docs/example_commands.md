# Example Commands


Expected local placement after Kaggle download:
```text
/path/to/flowsage_pure_dataset_with_init_rpt_full_logs_reports_20260506/data
/path/to/flowsage_pure_dataset_with_init_rpt_skyjpeg_logsample_20260506/data
```

Set `PACKAGE_ROOT` to the parent directory of `data/`.

Run the reviewer-safe default workflow:
```bash
cd submitready_workflows
PACKAGE_ROOT=/path/to/dataset_package bash scripts/run_all_submitready.sh
```

Inspect commands without executing them:
```bash
PACKAGE_ROOT=/path/to/dataset_package bash scripts/run_all_submitready.sh --dry-run
```

Run only package verification:
```bash
PACKAGE_ROOT=/path/to/dataset_package bash scripts/run_dataset_pipeline.sh
```

Full package verification with all materialized logs required:
```bash
PACKAGE_ROOT=/path/to/flowsage_pure_dataset_with_init_rpt_full_logs_reports_20260506 \
  REQUIRE_MATERIALIZED_LOGS=1 \
  bash scripts/run_dataset_pipeline.sh
```

Compact reviewer sample verification:
```bash
PACKAGE_ROOT=/path/to/flowsage_pure_dataset_with_init_rpt_skyjpeg_logsample_20260506 \
  bash scripts/run_dataset_pipeline.sh
```

Run only the standard-library smoke baseline:
```bash
PACKAGE_ROOT=/path/to/dataset_package TARGET_DATASET=asap7_gcd MAX_ROWS_PER_SPLIT=50 bash scripts/run_baselines_pipeline.sh
```

Optional full-source experiments:
```bash
BASELINE_MODE=single_xgb bash scripts/run_baselines_pipeline.sh
BASELINE_MODE=lodo_xgb bash scripts/run_baselines_pipeline.sh
BASELINE_MODE=crossnode_xgb bash scripts/run_baselines_pipeline.sh

RUN_QWEN=1 MODE=zeroshot bash scripts/run_all_submitready.sh
PACKAGE_ROOT=/path/to/dataset_package RUN_LLM_API=1 PROVIDER_KEY="<provider_key>" MAX_SAMPLES=5 bash scripts/run_all_submitready.sh
```

Full log/report package:
```bash
PACKAGE_ROOT=/path/to/flowsage_pure_dataset_with_init_rpt_full_logs_reports_20260506 \
  bash scripts/run_all_submitready.sh
```

Verify the full package and require all materialized log files:
```bash
REQUIRE_MATERIALIZED_LOGS=1 \
PACKAGE_ROOT=/path/to/flowsage_pure_dataset_with_init_rpt_full_logs_reports_20260506 \
  bash scripts/run_dataset_pipeline.sh
```
