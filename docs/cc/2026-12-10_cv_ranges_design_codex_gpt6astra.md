What this is: Astra's design for fitting error-correlation ranges to set the buffered CV's distance, 10 December 2026. Who wrote it: Astra (OpenAI Codex, gpt-6-astra), read-only.

This gives Chris error-correlation ranges for choosing one recorded buffer distance.

Use **`loc100_linear` and `lin_cover_noloc`**, retaining the cheap check’s comparison: 72 series, separately by model, month and cover-direction holdout. Use signed `predicted − observed` errors on common, usable, positive-target cells at every training distance. Reconstruct them from the saved prediction RDS files; the cheap-check folder contains only aggregates. Retain checksum checks and use the saved candidate list when repeating its scoring.

Detrend each series with unweighted `lm(error ~ x + y)`, where x/y are longitude/latitude. This removes broad geographic drift before estimating stationary residual structure. The geographic plane is a local judgement, supported as a standard method by [Pebesma’s documented spatial-trend example](https://r-spatial.github.io/gstat/reference/variogram.html); it avoids a flexible smoother absorbing the correlation being measured.

Extend `cv_semivariogram()` first: reuse `great_circle_km()`, unordered within-series pairs and 100-km bins, replacing overflow with finite bins through the observed maximum. Return actual mean pair distance per bin.

Fit **nugget plus spherical**:
\[
\gamma(h)=c_0+c\{1.5u-0.5u^3\},\quad u=\min(h/a,1),\ h>0.
\]
Use bounded base-R `optim()`, nonnegative nugget/partial sill, positive range, and fixed starting values. Minimise weighted squared discrepancies with \(N_b/\bar h_b^2\), [gstat’s documented default](https://r-spatial.github.io/gstat/reference/fit.variogram.html); omit empty bins. **gstat is absent** from the specified library. Installing it needs Chris’s approval; base R needs no dependency addition.

Require convergence, identifiable parameters and an empirically supported plateau. For a continuing rise, report **“beyond the largest distance examined (D km)”**, numeric range `NA`; never extrapolate. Flat, singular or failed fits receive distinct unresolved statuses. Plateau interpretation is recorded judgement.

Write a range table containing model/month/holdout, cells, pair counts, maximum distance, nugget, partial sill, range and status. Update the existing faceted figure with empirical points, pair-count sizes, fitted curves and range marks. Chris chooses one distance; unresolved series remain visible rather than disappearing from quantiles. Set one `BUFFER_KM` in the buffered tool, record value, rationale and input checksum; its prepare step then reports feasibility.

Hand check: nugget .01, partial sill .04, range 200 km gives semivariances **.0246875, .0375, .05, .05** at 50, 100, 200, 300 km.

Estimated additions/removals; no moves. Documentation paths are under `docs/cc/`; buffered-tool figures are incremental to its approved build.

| File | + / − |
|---|---:|
| `R/cross_validation.R`—detrend/fit helpers; extend existing helper | 85 / 8 |
| `tools/check_cv_far_cells.R` | 40 / 20 |
| `tools/cross_validate_buffered.R` | 4 / 1 |
| `tests/test_cross_validation.R` | 35 / 4 |
| `verification/2026-12-10_cv-ranges.R` | 35 / 0 |
| `verification/2026-12-10_cv-ranges_report.md` | 20 / 0 |
| `2026-12-10_cv_ranges_design.md` | 65 / 0 |
| `2026-12-10_cv_ranges_changelog.md` | 10 / 0 |
| `2026-12-04_buffered_cv_brief.md` | 3 / 0 |
| `README.md` | 1 / 1 |
| Both living question files, each | 0 / 0 |

One `verify_change.R` job in its own worktree: parsing, hand cases, unresolved-fit checks, unchanged-score comparisons and one saved-prediction run. **72 trend/variogram fits; zero albedo-model refits.**

Publisher identities and supporting passages checked:

- Roberts et al. (2017), [*Cross-validation strategies for data with temporal, spatial, hierarchical, or phylogenetic structure*](https://doi.org/10.1111/ecog.02881), *Ecography* 40:913–929: residual range as minimum separation.
- Telford & Birks (2009), [*Evaluation of transfer functions in spatially structured environments*](https://doi.org/10.1016/j.quascirev.2008.12.020), *QSR* 28:1309–1316: detrended residual ranges; their detrending addresses response-gradient bias.
- Ploton et al. (2020), [*Spatial validation reveals poor predictive performance of large-scale ecological mapping models*](https://doi.org/10.1038/s41467-020-18321-y), *Nature Communications* 11:4540: held-out errors; short ranges cannot certify independence.
- Valavi et al. (2019), [*blockCV: An R package for generating spatially or environmentally separated folds for k-fold cross-validation of species distribution models*](https://doi.org/10.1111/2041-210X.13107), *MEE* 10:225–232: variogram-informed separation.
- Pebesma (2004), [*Multivariable geostatistics in S: the gstat package*](https://doi.org/10.1016/j.cageo.2004.03.012), *Computers & Geosciences* 30:683–691: OLS detrending and spherical models.

Not worth doing: all-candidate curves, model-family searches, new modes, bootstrap machinery or automatic buffer selection.