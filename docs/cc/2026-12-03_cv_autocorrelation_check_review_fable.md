# CV autocorrelation check: Fable's review of Astra's design

**What this is:** the adversarial review of `2026-12-03_cv_autocorrelation_check_design_codex_gpt6astra.md`.
**Who wrote it:** Fable (Claude, science-reviewer role, read-only), 3 December 2026. Numbers are its own sums from saved CSVs; nothing was run.

**Verdict.** Build the check at about a third of the designed size, and delete the decision rule: it says "build the buffered design" whatever the check finds.

**Benefit.** A reviewer sees how far albedo errors stay correlated, where 250 km sits on that curve, and that the model choice does not move with the cutoff wherever there is data to test it.

**Useful deletions first** (line counts are rough estimates)

| Cut | Lines |
|---|---:|
| The decision rule (finding 1) | −6 text |
| Read-off ranges as extra cutoffs: under 500 km they fall between cutoffs already scored, and beyond it no far side exists | −15 |
| Model 8's curve; holdouts pooled within a month (pairs still within one holdout). 108 curves become 24 | −10 |
| Parameterising `cv_scoring_rows()`: give the tool's own `far_rows()` a cutoff and a side, leaving protocol 2's selector and its ten call sites alone. Both reviewers ruled this option out on 26 November; it needs Chris's approval | −8 |
| The verification's source-rewriting step: the tool's own under-250 row must equal `scores.csv` | −6 |
| "Largest contribution" columns; records beyond the changelog, a README line and the write-up's far-cell section | −110 |

Bottom-up, what remains is about +120/−40 against +350/−60: tool +45/−12; one semivariogram function in `R/` +10; test +6; spec +15/−10 as changes to a copy of 29 November's; records +40/−15.

**Hand check** (my sums from the saved CSVs; nothing run, nobody has checked them)

*Far side at 500 km.* Directions 1 to 3 are the cover departures "less evergreen", "less open land" and "less summergreen".
- Ten-block rule: direction 1 passes, with 16 blocks in July and 10 in December. Direction 2 fails (5 and 7). Direction 3 fails (5). That leaves 12 of 36 direction-months and 44.7% of the target weight.
- 62.8% of that weight is one cell: Unimak Island, alone in direction 1's shallowest cover band.
- Scores: the chosen `loc100_linear` 0.0094; `lin_cover_noloc`, the same model without its location term, 0.0163. Without the Unimak band: 0.0049 against 0.0378.
- Unimak's block is missing from 36% of resamples, where the no-location deficit jumps from 0.0069 to 0.033. That alone gives a standard error of at least 0.012. By this bound the one-standard-error rule chooses `lin_cover_noloc` because of one island cell.

*Semivariogram.* Three cells on a meridian at 0, 1 and 3 degrees, errors +0.1, −0.1, +0.3: pairs at 111, 222 and 334 km give 0.02, 0.08 and 0.02, and the 0–100 km bin is empty. Their mean, 0.04, equals the variance of the errors, as it always must. Astra's two-cell case is right, but it still passes if the tool's squared-error table is used by mistake.

**Findings**

1. **Blocker (design text): the rule cannot return "robust".** "Evaluable" is undefined where the outcome is decided. If the 500 km far side counts, the choice changes; if not, "missing coverage" applies. Either way: build. Fix, removing text and adding no code: state now, from the frozen geometry, which sides are read as a choice (both at 100 and 250 km; under 500 km) and that 500 km or more is described only. Under 100 km keeps only the two shallowest cover bands, 84.5% of the weight.
2. **Should-fix: what is measured and what it supports.** Removes lines.
   - Validation-to-validation pairs suit `lin_cover_noloc`: its errors do not depend on where training cells are, so they show the structure a location term can borrow. For models with a location term, error depends on distance to training, and saved tables already measure that. Inside the cover range the winner's RMSE is 0.043, 0.046 and 0.049 at under 100, 100–250 and 250–500 km.
   - A range read by eye is not defensible. Every curve must cross its own variance line somewhere. The errors are not detrended, though Astra's own record of the published recipe says detrended. Withheld cells are the cover tails, so long lags compare regions.
   - It can support: the correlation left at each cutoff, by month; a floor for the later buffer; a check on the 5-degree bootstrap blocks.
3. **Should-fix: 100 km.** No lines. North–south neighbours are 111 km apart, so "100 km or more" includes cells adjoining training, and the first bin holds east–west pairs only. Both reviewers recorded this on 24 November.
4. **Nit: records.** Astra's correction is right: 1.33 standard errors is `loc30_tp50` (a coarser location term); 48% is of the margin over the runner-up `loc100_tp50` (1.35). For `loc30_tp50`, 29% is the Unimak cell and 27% that block. The design omits the brief's item 4, what a reviewer would still object to: no neighbour is ever removed from training, and far cells lie wherever the cover tails happen to be.

**What the proposed verification misses**
- The pair-weighted mean of each curve equals the error variance (needs an open top bin).
- The three-cell case, with errors of opposite sign.
- Every side by the independent route from `by_distance_month.csv`, whose bands are exactly 100, 250 and 500 km.
- Pinned: the 500 km far side has 12 direction-months and represented weight 0.447.

**Questions for Chris**
1. Is the buffered build decided? Decisions file, 29 November: "not built now". Brief: "He will decide on building the buffered design after seeing this". My instructions: he "wants the full buffered design ... built afterwards". If decided, no rule is needed; meanwhile the design keeps one.
2. Lowest cutoff: 100 km, his example, or 150 km, which puts all eight neighbours on the near side north of 25°N? Meanwhile 100.
3. If the later buffer needs a number: held-out errors as designed, or residuals of the saved full-data no-location fits approved on 24 November (even coverage, about 8 more lines)? Meanwhile held-out errors.

**Not worth doing.** Variogram fitting or detrending. Boundary fixtures: no row sits on a cutoff. A test of fixed eligibility: direction 1's June is scored on every side, so the failed candidate stays ineligible; the zero-line change itself is fine. A 500 km score without Unimak. Larger-block resampling.

**Not checked.** No R: standard errors and choices on new sides are my bound, not results. Block counts at 500 km for July and December only; under 100 km for July, December and January. No paper re-read (no web access). `.rds` files, the 23 November designs, `README.md` and `tests/test_cross_validation_stages.R` not opened.

**Paths**
- Design reviewed: `/home/expert/Documents/contracting/Andria/paleo-RF-wt/cv-autocorr/docs/cc/2026-12-03_cv_autocorrelation_check_design_codex_gpt6astra.md`
- Tool: `/home/expert/Documents/contracting/Andria/paleo-RF-wt/cv-autocorr/tools/check_cv_far_cells.R` (`far_rows()` line 25; squared-error table lines 39-40; eligibility line 46)
- Selector: `/home/expert/Documents/contracting/Andria/paleo-RF-wt/cv-autocorr/R/cross_validation.R` (lines 32-34)
- Astra's record that the published recipe detrends: `/home/expert/Documents/contracting/Andria/paleo-RF-wt/cv-autocorr/docs/cc/2026-11-24_cv_spatial_folds_review_reconciliation_codex_gpt6astra.md` (line 36)
- The 100 km grid point: `/home/expert/Documents/contracting/Andria/paleo-RF-wt/cv-autocorr/docs/cc/2026-11-24_cv_spatial_folds_review_fable.md` (lines 130-136)
- Distance option ruled out: `/home/expert/Documents/contracting/Andria/paleo-RF-wt/cv-autocorr/docs/cc/2026-11-26_cv_far_cells_check_reconciliation_fable.md` (lines 12 and 82)
- Decisions: `/home/expert/Documents/contracting/Andria/paleo-RF-wt/cv-autocorr/docs/cc/2026-11-26_cv_spatial_folds_decisions.md` (item 6)
- Saved protocol 2 tables: `/home/expert/Documents/contracting/Andria/paleo-RF-verify/1d31cfc/.rundirs/cv2-holdouts/output/cross_validation_v2/` (`validation_cells.csv`, `target.csv`, `by_distance.csv`, `by_distance_month.csv`, `inrange_by_distance.csv`, `scores.csv`)
- Far-cell outputs: `/home/expert/Documents/contracting/Andria/paleo-RF-verify/b140008/.rundirs/cv-far-cells-4/far/` (`far_scores.csv`, `far_by_block.csv`)

Files read: 35 in full or part; 68 tool calls before this hand-back.
