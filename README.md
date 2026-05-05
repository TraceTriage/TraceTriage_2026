# TraceTriage Submission Artifact (2026-05-04)

This directory contains the sanitized, double-blind TraceTriage dataset artifact and reviewer-safe smoke workflows.

## What is included
- `release_package_full/`: full sanitized dataset package (current build size: about `115G`).
- `release_package_smoke/`: small smoke-test dataset package (`200` rows per dataset; current size about `2.6G`).
- `submitready_workflows/`: reviewer-safe verification and smoke-test entry points.
- `requirements.txt`: reviewer-safe workflow requirements.
- `scripts/verify_release_package.py`: consistency/privacy verifier.
- `scripts/experiments/`: reviewer-facing baseline, Qwen, and LLM API experiment scripts.
- `scripts/sanitize_and_materialize_release.py`: internal sanitization/materialization utility.
- `scripts/run_sanitize_release_smoke.sh`: internal smoke package rebuild helper.
- `scripts/run_sanitize_release_full.sh`: internal full package rebuild helper.
- `reports/release_package_full_verification.json`: latest full-package verification report.

## Reviewer-safe commands
The default reviewer workflow verifies the existing package and runs a small standard-library smoke baseline. It does not rebuild the package, access private source directories, call external APIs, or require GPU/model weights.

```bash
cd submitready_workflows
bash scripts/run_all_submitready.sh
```

Dry run:
```bash
bash scripts/run_all_submitready.sh --dry-run
```

Verify an existing package:
```bash
python3 scripts/verify_release_package.py \
  --package-root release_package_full \
  --write-report reports/release_package_full_verification.json \
  --report-package-root release_package_full
```

Run optional full XGB baselines from this submission artifact:
```bash
cd submitready_workflows
BASELINE_MODE=single_xgb bash scripts/run_baselines_pipeline.sh
BASELINE_MODE=lodo_xgb bash scripts/run_baselines_pipeline.sh
BASELINE_MODE=crossnode_xgb bash scripts/run_baselines_pipeline.sh
```

Run optional Qwen experiments from this submission artifact:
```bash
cd submitready_workflows
RUN_QWEN=1 MODE=zeroshot bash scripts/run_all_submitready.sh
```

Run optional LLM API experiments from this submission artifact:
```bash
cd submitready_workflows
RUN_LLM_API=1 PROVIDER_KEY="<provider_key>" MAX_SAMPLES=10 bash scripts/run_all_submitready.sh
```

## NeurIPS 2026 dataset submission
Submission helper files are included for the NeurIPS 2026 Evaluations & Datasets dataset-hosting workflow:

- `NEURIPS_2026_DATASET_SUBMISSION_CHECKLIST.md`: upload and OpenReview checklist.
- `metadata/tracetriage_croissant_template.json`: Croissant metadata template with TODO fields for the final hosted URL, DOI, license, contact, and archive checksum.
- `metadata/responsible_ai_metadata.md`: Responsible AI metadata draft to copy into the final validated Croissant file.

The Croissant file in this local package is a template. After uploading the artifact to the chosen hosting platform, fill the real URL/license/contact fields and validate the final Croissant JSON before submitting it to OpenReview.

## Internal rebuild helpers
The `scripts/run_sanitize_release_*.sh` commands are internal rebuild helpers. They are not the reviewer default path and may require original source artifacts that are not part of this double-blind submission artifact.

## Current verified status (full package)
- Dataset count: `10`
- Total rows: `81,041`
- Split counts: `train=64,931`, `val=8,081`, `test=8,029`
- Absolute-path leak checks: pass
- Manifest/split consistency checks: pass

From `reports/release_package_full_verification.json`:
- `aggregate_digest_manifest_and_splits_sha256_of_file_sha256`:
  `232e8443d9c694f8916595c895aa80685a2ccf4c7e511231ddd984430a79efe2`
- `aggregate_digest_manifest_and_splits_sha256_raw_concat`:
  `6918757946b51ef0eaa9ea1b4a7d191611c8a079e2e5465f1dfb55bf48bad5b0`

## Important consistency fix applied
In the source package, `splits/train|val|test.csv` file membership is not fully aligned with each row's `split` field.  
For release packaging, split files are rebuilt from `track1_prefix_manifest.csv` using the row-level `split` label to guarantee:
- split file membership matches manifest labels exactly.
- global split totals match paper-reported `64,931/8,081/8,029`.

## Privacy policy
- `prefix_log` and `prefix_log_path` are rewritten to package-relative paths under `logs/openroad/...`.
- Referenced logs and reports are materialized inside `release_package_full/logs/openroad/` and `release_package_full/reports/openroad/`.
- `history_csv` and `task_dir` are blanked.
- Do not publish unsanitized artifacts containing personal absolute paths, private source paths, API keys, API endpoints, or response identifiers.
