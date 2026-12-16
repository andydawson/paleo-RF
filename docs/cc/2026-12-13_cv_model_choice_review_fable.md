**Verdict.** Astra's numbers all check, and its bottom line stands: do not switch from location 100 (`loc100_linear`) to location 12 (`loc12_linear`) on the buffered score. Its reasoning is half right, it omits four things on file, and its question is too narrow.

**Benefit.** The paper states what the model choice rests on and whether the forcing depends on it.

**Hand check.**
- 0.120314 / 0.128158 = 93.9%; March–September 99.5%, December 76.6%.
- Ratios 0.89, 2.99, 4.81 agree; at 838 km location 100 trails by 1.89.
- +0.00282 and −0.00547 agree (`capacity.csv:26,20`). Direction, which Astra omits: evergreen falls 9–16 points in the 14 cells read (`endpoints.csv:85–98`); the planted "evergreen is darker" truth gives +0.023 (`summaries.csv:5`).
- One cell, two slices, straight-line cover: place cancels on the logit scale, so the cover slopes alone set the sign (`6_prediction_model.R:62`).

**Findings** (advice and wording; no code lines).

1. **Should-fix: neither score tests what the forcing uses.** The hindcast does predict at fitted places. But there the place term is already fitted, and the forcing needs the cover slopes. Both scores are albedo errors at cells left out of the fit, so both carry place error. The confounding worry is fair against the nearby score and unanswered by the buffered one. Whether place absorbs cover is not shown either way: April's response runs −0.045, −0.024, −0.009, −0.002, −0.036 for location terms 0, 12, 30, 100, 500 (`capacity.csv:2–14`), and in the planted-effect checks the location term used about 2 effective degrees of freedom against 91 in the real fit (`terms.csv:55,415`).

2. **Should-fix: omitted evidence.**
   - Andria favoured spatially blocked folds: the nearby method "does not yet do what she agreed to" (questions file `:388–403`).
   - Location 12's April–May sign is the one a no-location model invents when no cover effect is planted (−0.025, −0.018; `summaries.csv:35,89`). In January it is location 100, not 30, that opposes the published guides (17 November record `:51–55`, unrechecked).
   - Long-range rankings disagree: 500 km or more from training in the nearby run, location 100 scores best (0.097; 12 and 30: 0.169, 0.270; `distance_scores.csv:85–91`, 122 cells).
   - "3 standard errors" overstates: 5-degree blocks are resampled as independent, though a cluster's cells share one fit and one gap (`cross_validation.R:320–326`). Report errors, not the multiple.

3. **Should-fix: papers** (from memory). Milà and Trachsel–Telford say what Astra reports, but about estimating accuracy, not sizing a place term; and Trachsel–Telford's recipe (separation at the error-correlation range) is how 590 km was set, so it cannot be cited against the buffered score. Hu et al. supports only reporting transfer separately.

4. **Nit.** The "new places" claim also sits at write-up `:117–135` and decisions `:26–29`.

**Advice and claims.**
- *Keep location 100.* Can: best prediction for unfamiliar cover near sampled places; order reverses with 590 km separation. Cannot: spatially independent selection; a validated cover response.
- *Switch to location 12.* Can: chosen as Andria agreed. Cannot: good fit at the hindcast's own cells (0.073 against 0.049). The hemlock step darkens in April and May (−0.024, −0.005; intervals exclude zero); every run redone (544 fits, checked).
- I advise the first, as provisional. **Missing:** one all-days run with location 12, compared by `tools/compare_cv_hindcasts.R` (192 fits, no new code), to show which forcing results survive either choice.

**Questions.** Andria: which score chooses; show both forcings? Chris: approve that run?

**Not worth doing.** Astra's three; repairing `capacity.csv`'s overlap columns (intercept only); planted-effect checks for location 12.

**Not checked.** No R; no paper opened; prediction files unread, so no month or region split of the buffered margin; "527 of 6,940".

Paths: `paleo-RF-verify/bc15a9d/.rundirs/buffered-cv-prepare/cv2-holdouts/output/cross_validation_v2/separation/` (capacity, summaries, endpoints, terms); `paleo-RF-verify/bc15a9d/.rundirs/cv-ranges/out/` (distance_scores, far_at_place); `paleo-RF-verify/buffered-590-fits/output/cross_validation_v2/comparison.csv`.

Files read: 50; tool calls: 80.

*(Fable, science-reviewer role, 13 December 2026; saved verbatim by the main session.)*
