# TEA framework reproducibility materials

Associated manuscript: *Trust Does Not Travel Automatically: An Attributional Framework for AI Recommenders and Marketplaces*.

This repository contains reproducible analysis code, aggregate outputs, source manifests, and documentation. It does not contain respondent-level raw data.

## Scope and limits

The available public datasets do not jointly measure AI-recommender trust and platform trust in the same respondents. The secondary analyses therefore illustrate separate construct domains; they do not estimate the cross-target routes in the TEA framework.

The Vietnam AI ordinal CFA/SEM results in the manuscript were first generated in an archived Google Colab R 4.6.2 run. The archived transcript records convergence and diagnostics, but a fresh GitHub Actions execution is required before describing the analysis as independently reproduced.

## Reproduce Vietnam AI ordinal CFA/SEM

1. Download the Mendeley Data V1 workbook from https://doi.org/10.17632/g8j96ynx9j.1 under its applicable licence.
2. Confirm the file SHA-256 is `a8d9b22c631f0570cc68f8ce3f468457b726af9a8c6d92637efc17726d4de898`.
3. Install R 4.6.2 and the pinned package versions using `R/install_pinned_packages.R`.
4. Run:

```bash
Rscript --vanilla R/reproduce_vietnam_ai_ordinal_models.R \
  "/path/to/Data (20260522)_FINAL.xlsx" \
  "./outputs/vietnam_ai_ordinal_clean_rerun"
```

The model uses an eight-factor ordinal WLSMV CFA, theta parameterization, the seven-factor alternative, and the source-specific SEM estimated with both `nlminb` and BFGS. It records package versions, warnings, convergence, gradients, Hessian and VCOV checks, standardized estimates, fit statistics, and Holm-adjusted path results.

## GitHub Actions

The repository contains:
- `.github/workflows/python-validation.yml` — Python validation and R syntax parsing.
- `.github/workflows/r-ordinal-reproduction.yml` — manual clean R 4.6.2 reproduction. It requires the direct HTTPS download URL for the source workbook as a workflow input.

After adding the files, open **Actions → Vietnam AI ordinal CFA-SEM reproduction → Run workflow** and provide the direct workbook URL. Inspect the uploaded artifact and logs; a green workflow status alone is not sufficient without checking model diagnostics and output values.

## Data handling

Raw respondent-level source files are not included. Obtain each source from its original repository and follow its licence and terms. Do not upload personal data or source datasets into this repository unless redistribution is permitted.

## Current execution status

- Python analyses and provenance audits: previously re-executed; archived output comparison is included.
- R/lavaan clean rerun: **not yet run on GitHub Actions**.
- Public GitHub repository: source repository is being populated.
- DOI: none assigned yet.
- Ethics determinations and author declarations are external responsibilities and are not implied by this repository.
