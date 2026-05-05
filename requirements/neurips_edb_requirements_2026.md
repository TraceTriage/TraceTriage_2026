# NeurIPS 2026 E&D Track Requirements (for this dataset work)

> Checked on: 2026-05-04 (local time Asia/Shanghai)

## Primary official pages
- Call for E&D submissions:
  - https://neurips.cc/Conferences/2026/CallForEvaluationsDatasets
- E&D hosting requirements:
  - https://neurips.cc/Conferences/2026/EvaluationsDatasetsHosting
- E&D FAQ:
  - https://neurips.cc/Conferences/2026/EvaluationsDatasetsFAQ

## Key points relevant to your packaging
1. Final dataset+code must be available by **2026-05-06 AoE** (for accepted E&D papers).
2. For **dataset contributions**, a validated **Croissant metadata file** is required (minimum RAI fields included).
3. Large dataset policy: if full data is >4GB, provide at least one sample under 4GB and include clear access instructions for full data.
4. Hosting must be on stable, public, long-term infrastructure (private/expiring links are not acceptable).
5. Released artifacts must support reproducibility of paper claims (data + code + clear instructions).

## Practical implication for TraceTriage now
- You already have structured manifests/splits and many run logs.
- You still need to finalize:
  - Croissant metadata file(s).
  - A curated release manifest that maps paper tables to exact files/scripts.
  - A final hosting-ready package split (sample vs full, if size threshold is exceeded).

## Additional caution (paper submission policy)
- Keep anonymity requirements for paper review stage where applicable.
- Ensure code/data links and metadata do not leak author identity if the submission stage requires blind review.

