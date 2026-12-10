What this is: Astra's reconciliation of its range design with Fable's review, 10 December 2026 (one round). Who wrote it: Astra (OpenAI Codex, gpt-6-astra), read-only.

This gives Chris defensible ranges for choosing one buffer.

1. **Deletion 1—AGREE:** fit existing bins below 2,000 km; retain overflow descriptively. Rechecked long-lag weight: approximately 1%. **DISAGREE:** absent plateau does not necessarily mean “beyond 2,000”; flat or declining curves establish no lower bound.
2. **Deletion 2—AGREE:** replace unscaled `optim()` with a range grid. **DISAGREE:** unrestricted `lm` and the 200-km floor. Raw-data checks using actual mean distances give a negative nugget (−0.000543, location-model d2/January); no-location d3/July favours 160 km. Use [nonnegative boundary refits](https://r-spatial.github.io/gstat/reference/fit.variogram.html). Settling checks: detrended data, known parameters and errors scaled ×0.01.
3. **Deletion 3—AGREE:** drop point sizes, additional checksum, candidate-list edit and duplicate design.
4. **Question 1—AGREE:** plane, paired models, spherical form and mean distances. **DISAGREE** that three coefficients guarantee harmless detrending: the plane removes spatial variation. Compare raw/detrended curves; retain this as judgement.
5. **Precedent—AGREE, qualified:** re-read passages support [Roberts’s minimum separation](https://doi.org/10.1111/ecog.02881), [Telford–Birks’s environmental detrending](https://doi.org/10.1016/j.quascirev.2008.12.020), [Ploton’s CV-error variograms](https://www.biom.uni-freiburg.de/mitarbeiter/dormann/ploton2020nature-communications.pdf#page=3), and [Valavi’s predictor ranges/residual reassessment](https://doi.org/10.1111/2041-210X.13107). None establishes this exact recipe.
6. **Question 3, arithmetic, tests—AGREE:** rechecked separate pairs, 259–563 cells, minimum 166 pairs and spherical arithmetic. Winter “750 km” remains an undetrended illustration. One immaterial geography correction dropped.

**UNRESOLVED—Chris:** use chosen-model ranges, no-location ranges, or the longer paired range; then median or upper quartile?

Final design:

- Reconstruct signed errors on existing common positive-target rows; 72 separate series.
- Detrend `error ~ longitude + latitude`; reuse great-circle distances and 100-km bins.
- Fit nonnegative nugget/spherical sill using \(N/\bar h^2\), on a 10-km range grid through 2,000 km.
- Inspect fitted curves against empirical plateaus; unsupported/unidentifiable ranges get `NA` with a reason.
- Produce range table and existing faceted figure. Chris chooses; buffered preparation checks feasibility.
- Verify through `verify_change.R`: plane removal, parameter recovery, scaling, unsupported fits and unchanged scores; no albedo refits.

Estimated +/−; documentation paths under `docs/cc/`; no moves:

| File | +/− |
|---|---:|
| `R/cross_validation.R` |45/4|
| `tools/check_cv_far_cells.R` |25/13|
| `tools/cross_validate_buffered.R` |2/1|
| `tests/test_cross_validation.R` |25/0|
| `verification/2026-12-10_cv-ranges.R` |30/0|
| `verification/2026-12-10_cv-ranges_report.md` |20/0|
| `2026-12-10_cv_ranges_reconciliation_codex_gpt6astra.md` |50/0|
| `2026-12-10_cv_ranges_changelog.md` |10/0|
| `2026-12-04_buffered_cv_brief.md` |3/0|
| `README.md` |1/1|
| Both living question files, each |0/0|

Read-only: files unchanged; R execution unavailable.