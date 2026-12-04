What this is: Astra's refreshed design for the buffered cross-validation, 4 December 2026. Who wrote it: Astra (OpenAI Codex, gpt-6-astra), read-only.

**Verdict.** Build the buffered comparison after the approved `varcoef-1204` implementation; retain 250 km as a declared judgement.

**Benefit.** Tests unfamiliar cover mixtures after removing nearby training observations, alongside the existing nearby score.

**Design—deletion and reuse first.** Do not carry forward the proposed replacement of nearby selection, extra recovery/pipeline runs, or protocol-1 membership comparison into the buffered tool. Preserve existing nearby outputs.

Line references use `71156e2`. Move `tools/cross_validate_albedo.R:31–103,111–115,275–292,317–325,399–422` into `R/cross_validation.R`, retaining nearby wrappers. Source the random and calibration helpers there. Share file/checksum helpers using explicit filenames. Extract:

- `cv_validation_cells(cal,train_rows,test_rows,directions,month,holdout)`.
- Existing `fit_and_predict(id,month,train,valid)`, unchanged.
- `cv_fit_split(models,month,train,valid,cells,prediction_file,summary_file,holdouts_md5)`, preserving checkpoints and varcoef’s missing-candidate reuse.
- `cv_score_predictions(predictions,frozen,target,models,coefficients,seed)`: preserve completeness checks; include frozen `selected` in wide-table identifiers instead of recalculating the nearby mask; return choice/errors/signed-errors.

In new `R/buffered_cv.R`, implement `prepare_buffered(run,out)`, `fit_buffered(run,out)`, `score_buffered(run,out)`. A ten-line `tools/cross_validate_buffered.R <run> <out>` calls them sequentially. No modes or tuning options.

Preparation reads the completed sixteen-candidate nearby experiment, verifies its inputs, and freezes its target/directions. Use fixed 80% tails, without 70/90 fallback. Sort cells by x/y; cluster each tail into four groups using `sf` coordinates in ESRI:102008 divided by 1,000, seeded k-means, `nstart=25`. Use `withr_seed(derive_seed(CV_SEED,'buffered_cv',direction),…)`; freeze membership and seed.

For split `d1_g1`, exclude the **entire d1 tail**, plus cells <250 km from any group member, including members missing that month. Then apply monthly completeness. Test only complete group members. Recompute hull/departure/distance against actual remaining training rows. Require ≥748 training rows per split and ten positive-target 5° blocks per direction/month across usable splits. Report omitted geography; freeze all masks before fitting.

Keep **250 km**, the standing 3 December decision. The semivariogram evidence does not establish a universal independence distance warranting its replacement. Treat it as neighbour exclusion, not proof of decorrelation; cheap-check scores are not reported here. One/two latitude steps are approximately 111/222 km, so both are excluded.

Pool split predictions before `cv_score()`; preserve group weighting and overlapping directional appearances. Apply unchanged `cv_choose()` separately to nearby and buffered scores, using 1,000 paired 5°-block resamples. Never average cluster scores. Write separate buffered holdouts, predictions, fit summaries/status, coverage, per-cell distances and scores, plus both choices side by side. Preserve input hashes, seeds and code records.

**Hand check.** At 333 km a non-tail training cell remains; a distant tail cell does not. Observed (.2,.4), predicted (.3,.2), target weights (3,1): MSE=(3×.01+.04)/4=.0175; RMSE=.132288. An absent group weighing 4 gives represented weight .5 without changing MSE.

**Verification/jobs.** One exact-commit `verify_change.R` job runs tests, preparation, sequential fits and scoring: up to 4×3×12×16=2,304 fits, retries additional. One active single-thread GAM; discard after prediction/summary. Global maximum remains six jobs. Peak RAM is unmeasured.

Test buffer boundary, monthly missingness, whole-tail exclusion, group partition, pooled hand score, missing splits, failed-candidate ineligibility, unchanged nearby outputs, all sixteen candidates, and restored RNG state. Anchors alone cannot validate buffering.

**Estimated lines.** New/replacement +/− excludes moves; documentation paths below are under `docs/cc/`.

| File | +/− | Moved |
|---|---:|---:|
| `R/cross_validation.R` | 40/6 | +129 |
| `tools/cross_validate_albedo.R` | 10/0 | −129 |
| `R/buffered_cv.R` | 150/0 | 0 |
| `tools/cross_validate_buffered.R` | 10/0 | 0 |
| `tests/test_cross_validation.R` | 35/0 | 0 |
| `tests/test_cross_validation_stages.R` | 45/0 | 0 |
| `verification/2026-12-04_buffered-cv.R` | 65/0 | 0 |
| Its report | 40/0 | 0 |
| `README.md`; brief link; changelog entry | 1/0; 2/0; 8/0 | 0 |
| Scientific questions; general questions | 4/3; 0/0 | 0 |
| This design report | 70/0 | 0 |

Total including moves: **+609/−138 = +471**. Registry/configuration changes belong to varcoef.

**Precedent.** Valavi, R., Elith, J., Lahoz-Monfort, J.J. & Guillera-Arroita, G. (2019), “blockCV: An R package for generating spatially or environmentally separated folds for k-fold cross-validation of species distribution models,” *Methods in Ecology and Evolution* 10:225–232, [doi:10.1111/2041-210X.13107](https://doi.org/10.1111/2041-210X.13107), §§4.2–5 supports buffer exclusion and variogram-informed separation. Publisher identity/passages verified; four clusters and 250 km remain project judgements.

**Questions for Chris.** Later: nearby or buffered selection? Meanwhile neither result changes configuration.

**Not worth doing.** Radius search, new scheduler, bootstrap-by-cluster, automatic downstream winner runs.

**Not checked.** No execution; actual buffered feasibility and dedicated reference-checker validation remain outstanding.

Files read: rules, briefs/designs, protocol/contract/questions, CV callers/helpers/tests, configuration, verification records and CSVs; tools: read-only shell, published-literature web, three delegated checks.