# CV autocorrelation check: Astra's reconciliation with Fable's review

**What this is:** the one reconciliation round on the saved-prediction check, after `2026-12-03_cv_autocorrelation_check_review_fable.md`.
**Who wrote it:** Astra (OpenAI Codex, gpt-6-astra, ultra effort, read-only), 3 December 2026.

**Verdict.** Proceed with a smaller descriptive check. The buffered build is decided; Fable’s claimed one-SE bound is unproved.

**Benefit.** Show how model comparisons change with separation and provide evidence for reviewing the buffered design’s distance.

**Hand check.** Recalculation from `validation_cells.csv`, `target.csv` and `by_distance_month.csv` confirms that all twelve d1 months pass at ≥500 km; d2/d3 fail: **12/36 direction-months**, 1,412 rows, 16 blocks. Represented weight is 0.057266675/0.128157921 = **0.446844598**. The Unimak cell (−164.5, 54.5), present January–November, supplies 0.035989773/0.057266675 = **62.8459%**.

Reconstructed MSEs are **0.009414292** for `loc100_linear` and **0.016269633** for `lin_cover_noloc`; omitting that cell gives **0.004909599** and **0.037788589**. These are MSEs, not RMSEs.

For errors +0.1, −0.1, +0.3 at latitudes 0°, 1°, 3°, distances ≈111, 222, 334 km give semivariances 0.02, 0.08, 0.02. Their mean equals sample variance **0.04**. The proposed statistic is not implemented yet.

**Findings: reconciliation, useful deletions first.**

1. **AGREE—should-fix; design:24–42.** Cut the build rule, range-derived scoring thresholds, `mod8`’s curve, proposed largest-contribution columns and repeated at-place calculation. Extend the tool’s `far_rows()`, leaving the production selector unchanged. Delete verification’s distance-rewriting copy once <250 is an ordinary output. Preserve the Unimak disclosure in prose. These remove lines. Intermediate thresholds are not mathematically redundant; dropping them is a scope choice.

2. **DISAGREE—should-fix; Fable:29,35.** Island-omission probability is \(p=(15/16)^{16}=0.356074\), not a measured fraction of the proposed 1,000 draws. The apparent bound
   \[
   \sqrt{p(1-p)}(0.032879-0.006855)=0.012461
   \]
   substitutes deletion/original scores for conditional bootstrap means. [`cv_score()`](/home/expert/Documents/contracting/Andria/paleo-RF-wt/cv-autocorr/R/cross_validation.R:223) changes group means and surviving-group denominators; those substitutions are unjustified. Remove the guaranteed-choice claim. The seeded rescore settles it without new machinery. `lin_cover_noloc` wins if its paired SE reaches **0.006855341** and uncertainty is supported.

3. **AGREE on limits; DISAGREE on stronger interpretations—should-fix; Fable:37–39.** No-location errors still depend on training composition. Raw cover-tail variograms mix geographic structure and extrapolation bias; they establish neither a buffer floor nor adequate bootstrap blocks. [Telford–Birks (2009), §5](https://doi.org/10.1016/j.quascirev.2008.12.020) and [Trachsel–Telford (2016), §2](https://doi.org/10.5194/cp-12-1215-2016) discuss method-dependent ranges and detrending. Remove range claims rather than add detrending. Existing error-by-training-distance tables complement validation-pair variograms.

4. **UNRESOLVED—should-fix; Fable:16,44.** Pooling requires a pair-count-weighted within-holdout variance reference. Holdouts `{0,0.2}` and `{0.8,1}` each give 0.02; concatenated variance is 0.226667. I recommend retaining separate holdouts, avoiding extra weighting code and changing holdout composition across lags. Dropping `mod8` is agreed.

5. **AGREE—100 km and records; Fable:40–41.** North–south neighbours are ≈111 km apart. Retain 100 as a descriptive cutoff without an independence claim. `far_scores.csv` confirms the 1.33-SE comparator is `loc30_tp50`; the 48% statement concerns `loc100_tp50`. Explicitly state that training neighbours remain and far cells follow cover-tail geography. Replace obsolete “not built” and “nothing designed” records; preserve the separate distance decision.

**What the proposed verification misses.** Through `tools/verify_change.R`, reproduce near/far-250 results, reconstruct every side from monthly-distance CSVs after matching feasibility, and pin the 500-km coverage above. Add the opposite-sign fixture and complete-pair variance identity, including overflow beyond 2,000 km. Reuse existing boundary/eligibility fixtures. Seed-1 anchors cannot validate this statistic. Retain 1,000 paired resamples and `SEEDS$resample`; pipeline random streams remain unchanged.

**Questions for Chris.** Retain the recorded 250-km judgement, or explicitly revisit it after seeing the evidence? Meanwhile 250 stands. Keep holdouts separate, or pool with the corrected reference and disclose changing composition? Meanwhile retain separate panels. Full-data residuals need not be added to this saved-prediction check.

**Not worth doing.** Automatic radius selection, detrending, new bootstrap machinery or a separate island-deletion run. Two additional fixture proposals—boundary and eligibility—are dropped because existing tests cover them.

**Not checked.** Binary predictions, actual new bootstrap SEs/choices, reference-checker output or pipeline execution. Files remain unchanged.

**Agreed design; pooling remains unresolved.**

Extend `tools/check_cv_far_cells.R` to rescore `<d`/`≥d` at 100/250/500 km using frozen groups, weights, original candidate eligibility and per-side ten-block feasibility. Report scores, paired uncertainty, choices, missing-group resamples and support in one table; disclose the 500-km concentration.

Plot signed held-out errors for the matched location/no-location pair, all months, common positive-target rows, with within-holdout pairs only. Use 100-km bins through 2,000 km plus overflow, pair counts and sample-variance references. This supplies reasons to reconsider 250; it does not estimate sufficient separation.

Files: tool; one helper in `R/cross_validation.R`; existing CV tests; dated verification spec/report; README, changelog, method draft, decisions and living scientific questions. My inclusive estimate: tool +60/−30, helper +18, tests +12, new spec/report +95, records including this report +80/−15: **+265/−45 = net +220 lines**. Count copied specifications in full; Fable’s estimate counts only their edits. No configuration changes.

Files read: rules, overview, packet/method records, questions, regression contract, CV code/configuration/tests/specification and permitted CSVs; calls: 77 read-only shell calls, JavaScript arithmetic, two delegated audits and two literature lookups; no R or writes.