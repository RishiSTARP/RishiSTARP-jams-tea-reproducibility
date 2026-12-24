# R/lavaan reproduction status

Updated: 25 December 2026

## Current result

The clean R run is **not complete**.

- GitHub Actions provisioned R 4.6.2 successfully.
- The first workflow attempt stopped before data retrieval because of a workflow input expansion defect; this was corrected.
- The second attempt reached the data-download step but the Mendeley API ZIP endpoint returned HTTP 401.
- Because the source file was not obtained and its SHA-256 could not be checked, package installation and CFA/SEM fitting were not run. No new R model results were produced.
- The archived Google Colab outputs remain historical results, not a second independent reproduction.

## Current workflow

The workflow now requires a direct HTTPS file URL via **Actions → Vietnam AI ordinal CFA-SEM reproduction → Run workflow → mendeley_file_url**.

Use the direct downloadable file URL for the published Mendeley V1 workbook or a ZIP containing exactly `Data (20260522)_FINAL.xlsx`. Do not use the Mendeley landing-page URL or the OAuth-protected `api.data.mendeley.com/datasets/{id}/zip/file_downloaded` endpoint.

The workflow verifies the downloaded workbook against the source SHA-256:

`a8d9b22c631f0570cc68f8ce3f468457b726af9a8c6d92637efc17726d4de898`

If the hash does not match, the workflow stops before running the model.

## Required next step

Obtain the direct file-download URL from the Mendeley dataset download flow and enter it into the workflow input. After the workflow finishes, inspect the artifact and logs for:
- exact R and package versions;
- CFA convergence and post-checks;
- optimizer convergence for `nlminb` and BFGS;
- warnings, gradient and Hessian diagnostics;
- VCOV finiteness, symmetry and eigenvalues;
- fit measures, standardized loadings, CR/AVE, HTMT/HTMT2;
- SEM fit, standardized paths, Holm-adjusted p-values and R-squared.

Do not change the manuscript's status to "independently reproduced" until these outputs are inspected and compared with the archived Colab results.
