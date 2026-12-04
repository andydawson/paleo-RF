# Cross-validation folds (protocol 3): Chris's decisions after the adversarial reviews, 26 November 2026

Context: the brief, designs, reconciliations, reviews and review reconciliations are in `docs/cc/2026-11-23_cv_spatial_folds_*`
and `docs/cc/2026-11-24_cv_spatial_folds_*`. Chris answered four questions on 26 November.

1. **A check with no fits first.** Approved: score protocol 2's saved predictions on withheld cells 250 km or more
   from training with the protocol's own grouping, weights and block resampling. Put that score beside the nearby
   score, and give the area-weighted share of the past target at a fitted cell's own place. It is built as a check
   script (`tools/check_cv_far_cells.R`) run by a verification spec, before any decision on the 2,160 buffered fits.
2. **Whether the separated score chooses the model.** Left open until the check is seen. His decision of 24 November,
   that the new score chooses, is therefore not yet final.
3. **Buffer distance, if the buffered fits go ahead.** 250 km, recorded as a judgement, not an estimate. The
   correlogram (approved 24 November) is kept only as a monthly description for Andria, beside the existing table of
   error by distance; it does not set the distance.
4. **Clusters.** Seeded k-means, with a recorded seed, on coordinates converted to kilometres. The result is frozen in
   `holdouts.rds`.

Agreed by both reviewers and not put to Chris as a question: the ten-block rule applies per direction and month,
across usable splits, with any missing geography reported; the training-row rule applies per split.

## After the far-cell check, 29 November 2026

Chris answered three questions on 29 November, after the check and its two reviews
(`docs/cc/2026-11-26_cv_far_cells_check_*`).

5. **The far-cell score is reported beside the choice; it does not choose.** Protocol 2's score on nearby cells
   still chooses the model (location term with k = 100, linear cover). The far-cell score is reported with it, as
   evidence that the choice holds for new places, and its fragility is stated. This replaces his decision of
   24 November that the new score chooses.
6. **The buffered fits (protocol 3) are not built now.** Protocol 2 and the far-cell check are written up as the
   method. The design, the reviews and decisions 3 and 4 above stay on record, in case a reviewer asks for them.
7. **The check script is trimmed, verified, and then put to him for merging.** Both reviewers' agreed deletion is
   applied, and so are Fable's further trims (121 to 104 lines). It is verified with the spec the reviewers
   agreed.

## 3 December 2026 (Chris)

- **Buffered design: to be built.** Chris wants the full buffered design built after the saved-prediction check below.
  Whether its score chooses the model or is reported beside the nearby choice is decided after its results.
- **Saved-prediction check approved, kept lean:** re-score held-back cells under/over 100, 250 and 500 km from
  training, and plot error semivariograms of held-back cells for the chosen model and its no-location twin, with
  directions kept separate; evidence for choosing the buffer distance, not a rule for setting it. Design:
  `2026-12-03_cv_autocorrelation_check_*`. The 250 km judgement stands meanwhile.
