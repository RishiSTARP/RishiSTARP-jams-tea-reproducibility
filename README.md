# TEA framework reproducibility materials

Associated manuscript: *Trust Does Not Travel Automatically: An Attributional Framework for AI Recommenders and Marketplaces*.

This repository contains analysis code, aggregate outputs, source manifests and documentation. The Vietnam AI workbook is to be placed in `data/Data (20260522)_FINAL.xlsx` from the cited public Mendeley Data V1 record, under its displayed CC BY 4.0 licence, with attribution in `data/ATTRIBUTION.md`.

## Scope and limits

The available public datasets do not jointly measure AI-recommender trust and platform trust in the same respondents. The secondary analyses therefore illustrate separate construct domains; they do not estimate the cross-target routes in the TEA framework.

The Vietnam AI ordinal CFA/SEM results in the manuscript were first generated in an archived Google Colab R 4.6.2 run. The archived transcript records convergence and diagnostics, but the analysis is not described as independently reproduced until the fresh GitHub Actions run completes and its outputs are compared with the archived run.

## Source dataset and attribution

- **Dataset:** AI affordances, human-AI trust, and behavioral intentions among Gen Z users
- **Creator:** Marco Fabio Benaglia
- **Version:** 1
- **DOI:** https://doi.org/10.17632/g8j96ynx9j.1
- **Source page:** https://data.mendeley.com/datasets/g8j96ynx9j/1
- **Licence shown on source record:** CC BY 4.0
- **Expected workbook:** `Data (20260522)_FINAL.xlsx`
- **Expected SHA-256:** `a8d9b22c631f0570cc68f8ce3f468457b726af9a8c6d92637efc17726d4de898`

The original workbook must be preserved byte-for-byte. The source record's own ethics protocol applies to the original data collection; it is not an institutional determination for this separate secondary analysis.

## Reproduce Vietnam AI ordinal CFA/SEM

1. Place the exact Mendeley V1 workbook at `data/Data (20260522)_FINAL.xlsx`.
2. Confirm the SHA-256 above and retain the adjacent `data/ATTRIBUTION.md` and `data/SHA256SUMS.txt`.
3. Use R 4.6.2. Install packages with `R/install_pinned_packages.R`.
4. Run:

```bash
Rscript --vanilla R/reproduce_vietnam_ai_ordinal_models.R \
  "data/Data (20260522)_FINAL.xlsx" \
  "./outputs/vietnam_ai_ordinal_clean_rerun"
```

The model uses an eight-factor ordinal WLSMV CFA, theta parameterization, a seven-factor comparison, and the source-specific SEM estimated with both `nlminb` and BFGS. It records package versions, warnings, convergence, gradients, Hessian and VCOV checks, standardized estimates, fit statistics, reliability/validity diagnostics and Holm-adjusted paths.

## GitHub Actions

- `.github/workflows/python-validation.yml` — Python validation and R syntax parsing.
- `.github/workflows/r-ordinal-reproduction.yml` — clean R 4.6.2 reproduction.

Pushing the workbook to `data/Data (20260522)_FINAL.xlsx` triggers the R workflow automatically. It verifies the SHA-256 before package installation or model estimation. A manual run is also available under **Actions → Vietnam AI ordinal CFA-SEM reproduction → Run workflow**. A green workflow status alone is not sufficient; inspect the artifact and logs for convergence, fit, warnings, gradients, Hessian and VCOV diagnostics.

## Data handling

The Vietnam AI workbook is a public respondent-level dataset from Mendeley Data, redistributed under the source-record CC BY 4.0 licence with attribution. Do not add the other source datasets, the India–Russia candidate workbook, or any material whose licence or provenance does not permit redistribution.

## Current execution status

- Python analyses and provenance audits: re-executed; archived-output comparison included.
- Historical Colab CFA/SEM run: archived and reported separately.
- Fresh GitHub Actions R/lavaan rerun: pending until the exact workbook is present in `data/` and the workflow completes successfully.
- DOI: none assigned to this repository.
- Secondary-analysis ethics determination and author declarations: external responsibilities; not implied by repository contents.
