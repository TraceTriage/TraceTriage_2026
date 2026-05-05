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

The code assumes that the hosted dataset artifact has been restored so that
`release_package_full/` exists at the repository root, or that
`OUT_PACKAGE=/path/to/release_package_full` is set when running workflows.

## Quick Commands

Dry run:

```bash
cd submitready_workflows
bash scripts/run_all_submitready.sh --dry-run
```

Verify a restored dataset package:

```bash
python3 scripts/verify_release_package.py \
  --package-root release_package_full \
  --write-report reports/release_package_full_verification.json \
  --report-package-root release_package_full
```

Run the reviewer smoke workflow after restoring the dataset package:

```bash
cd submitready_workflows
bash scripts/run_all_submitready.sh
```

## OpenReview Fields

Use the hosted dataset page as `Dataset URL`.

Use the anonymous repository page for this code package as `Code URL`. If the
same hosting page contains both data archives and this code package, the same
URL can be used for both fields, provided reviewers can access the scripts and
documentation without authentication.
