# Brief: build the buffered cross-validation (refresh of the 23-24 November design)

What this is: the design brief for one change. Written by the main Claude session, 4 December 2026.

## Benefit
Gives a cross-validation score that a reviewer can accept as handling spatial autocorrelation: each held-back
group is scored with the training cells within a buffer distance removed, so the model cannot lean on nearby
places and must predict from what it learned about cover.

## Decisions on record
- 3 December (Chris): the buffered design is to be built; whether its score chooses the model or is reported
  beside the nearby choice is decided after its results (`2026-11-26_cv_spatial_folds_decisions.md`).
- The design of 23-24 November (`2026-11-23_cv_spatial_folds_*`, `2026-11-24_cv_spatial_folds_*`) is the starting
  point: four geographic groups per direction; for each group, remove training cells within the buffer, refit,
  score the whole group; up to 2,160 fits. A 100 km buffer is too small (the next cell north is 111 km away).
- The cheap check (merged 4 December: `tools/check_cv_far_cells.R`, error semivariograms) is evidence for the
  buffer distance, not a rule. Chris has not seen its results; the design may use them but does not report them.
- 4 December (Chris): a sixteenth candidate, loc100_varying, is being added (branch varcoef-1204,
  `2026-12-04_varying_coefficient_candidate_*`); the buffered design must score all sixteen.
- 4 December (Chris), on every design: rest on small reusable functions in R/ shared by every caller, plus the
  shortest script that calls them; no modes, flags or options; nothing for hypothetical uses; no over-engineering
  (`2026-12-04_hemlock_snow_comparison_brief.md`, Revision).

## Asked of the design
- What of the 23-24 November design still holds against today's code, and what changes; deletions first.
- The buffer distance and how it is set from the semivariogram evidence (one value, justified, with precedent from
  spatial CV in ecology / remote sensing, e.g. Roberts et al. 2017, Ploton et al. 2020, Valavi et al. 2019).
- Reuse: the fitting, scoring, block bootstrap and one-SE rule of `tools/cross_validate_albedo.R` and
  `R/cross_validation.R`; how much of the buffered fitting is the existing fit stage called with a different
  training set.
- Fitting jobs (count, memory, at most 6 verification jobs at once on the 48-core machine) and outputs.
- Files and +added / -removed per file, moved and new separately, code, tests, spec, docs.

## Decisions, 10 December 2026 (Chris)
- Approved the agreed design (`2026-12-04_buffered_cv_reconciliation_codex_gpt6astra.md`), built after the
  varying-coefficient candidate merges.
- Running: staged prepare / fit / score steps, so the feasibility table is read before any fitting, with up to six
  fits at once (about +90 lines; approved).
- Buffer distance: set from error correlation, as Chris intended on 3 December (the 3 December record's "evidence,
  not a rule" was the main session's wording, not his decision). Fit a variogram model to the held-back errors
  the cheap check saved, per month and direction, detrended; show Chris the ranges; he chooses one distance; the
  prepare step then shows feasibility at that distance. Design by Astra, review by Fable, line count before building.
- 10 December (Chris): approved the agreed range analysis (`2026-12-10_cv_ranges_reconciliation_codex_gpt6astra.md`),
  to be built by Sol (OpenAI Codex, gpt-6.2-sol, ultra effort). Which model's ranges set the distance, and which
  statistic, Chris decides on seeing both.
- 10 December (Chris), on seeing the ranges: keep every fitted range, including curves that peak and then fall,
  with a note in the table (Astra's final view; no published method blanks curves by eye). Leave the two series
  with no range within 2,000 km (no-location model, January direction 1 and October direction 2) out of the
  summary, listed beside it. Which statistic sets the buffer is still open: Chris noted that using the chosen
  model's ranges would be circular, since this cross-validation is what chooses the model.
- Code fixes agreed by both reviewers of the range code wait until the distance is decided.
- 10 December (Chris): the no-location model's ranges (lin_cover_noloc) set the buffer, because the chosen
  model's own ranges would be circular. Median 590 km or upper quartile 838 km: decided after the preparation
  step shows the training data each leaves (no model fits).
- 10 December (Chris): Sol builds the buffered cross-validation, provided the work is well specified (Fable checked
  the build specification against this design; its corrections were applied). Approved: the buffer distance is an
  input of the prepare command, recorded in the prepared file, instead of a constant in the tool (about +2 lines),
  so one verified version prepares at both 590 and 838 km.
- 11 December (Chris): buffer distance 590 km, the median of the no-location model's ranges, after Fable judged it
  defensible for the paper if the methods report what it leaves behind
  (`2026-12-11_buffer_distance_review_fable.md`): the quartiles, 655 km with the two no-range series counted as
  long, ranges by direction, December as the reason against 838 km, the distance fixed before any buffered fit,
  and no claim of independence beyond it. The 838 km preparation is kept in reserve. Fits approved (2,160).
- 11 December (Chris): approved two additions Fable suggested: a column giving each series' fitted correlation
  left at the buffer distance (tools/check_cv_far_cells.R, about +5 lines with its test), and a no-fit
  sensitivity check that re-scores the 590 km predictions on cells at least 838 km from training
  (tools/cross_validate_buffered.R, a few lines). Both built after the fits start; neither changes the fits.
- 11 December (Chris): the 838 km re-score keeps the ten-block minimum per direction-month, as the main scores and
  the far-cell check of 3 December do; thin direction-months are dropped and counted. Reading it: these are subsets
  of the 590 km fits, not an 838 km buffer.
