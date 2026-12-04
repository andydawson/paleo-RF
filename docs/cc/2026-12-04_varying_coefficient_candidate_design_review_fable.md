What this is: Fable's independent review of Astra's varying-coefficient design, 4 December 2026. Who wrote it: Fable (Claude, science-reviewer role), read-only.

**Verdict.** Science and arithmetic right; twice the code needed. Lean version about +147/−26 (code, tests, verification), inside the approval. One caller missed, one silent path.

**Benefit.** Tests whether latitude-varying cover effects predict withheld mixtures better.

**Hand check.** 1+99+49+4+4 = 157; numeric by-smooths are uncentred, so each contains the constant slope. Fixture generator (A=1, sd(ET)=0.1), cells at z(y) = −1, 0: b = −0.75, −0.5; logit change −0.75, −0.5 (0.1·A·b/sd(ET)); albedo 0.0487→0.0236, 0.3550→0.2502; weights ¼, ¾ give −0.0848. Code agrees (b as a vector).

**Cuts (each removes lines).**
1. Term stamping (`cv_check_terms` and its tests): a new guard for a case that cannot arise; the fifteen formulas are already checked, and the 36 fits share one commit and a fresh copy. Keep: the fit stage keeps fits saved for the same holdouts and fits what is missing (needs Chris's yes).
2. `recovery_fits()` move: run the new truth as a fourth value of the existing `recovery` command, two if/else (fixed trio; datasets drawn from the frozen generator, named seeds). One caller, nothing to share.
3. Concurvity change: keep `CV_LOCATION_K` and `CV_COVER_FORM` for the fifteen-model table; loop the capacity comparison over their names. Each `CV_MODELS[<their logical>]` must then use those names (`R/cv_separation.R:194`, three test lines): R recycles silently. It also stops `recovery_models()` silently dropping the location-free comparator if the candidate wins.
4. Per-cell slope table: replicate noise is 2–5% of the contrast; the regional bias column suffices.

**Fix, missed.** `tools/check_cv_far_cells.R:47` gives the candidate an NA coefficient count, so the far-cell choice can prefer a larger model; one line changed. Copy the run to `.rundirs/cv2-holdouts`: frozen.rds stores relative paths.

**Essential tests.** 157 pinned (the existing setup-count line proves it); only the missing candidate is fitted and the fifteen's scores.csv stays byte-identical; the planted logit change by hand. Real run: the fifteen saved scores to the last digit, and one saved model refitted against its saved predictions.

**Not shown.** Script 6 predicts at every past cell, so in months with fewer fitted cells the candidate's slope may be extrapolated in latitude beyond them; no score sees it. The candidate is never fitted to the null truth. Record: added after the results were seen.

**Questions for Chris.**
- Planted slope: Astra's −0.5+0.25·z(y) never changes sign (northeast −0.59 to −0.72); loc100_linear's northeast bias is about a fifth to a quarter (estimated, not run), inside the existing pass rule. A sign-changing slope, e.g. 0.5·z(y) (northeast −0.19 to −0.44), mirrors the suspected winter failure and lets the existing rule decide. Nothing built meanwhile.
- Refitting all 576 in a fresh folder needs no tool change (36 were approved); reading two folders needs a new argument.

**Lean lines (+/−), no moves.** R/model_registry.R 9/5; R/cv_separation.R 5/3; tools/cross_validate_albedo.R 15/7; tools/check_cv_far_cells.R 1/1; tools/check_cv_separation.R 7/5; tests/test_model_registry.R 3/3; tests/test_cross_validation_stages.R 12/0; tests/test_cv_separation.R 10/2. Spec 45; tool-written report 40; docs 20.

**Not worth doing.** Exchange/covariance tests for the candidate: they test mgcv.

**Not checked.** Nothing run; mgcv's by-variable rule from memory.
