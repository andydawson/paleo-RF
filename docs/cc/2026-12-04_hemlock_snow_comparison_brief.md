# Brief: compare the all-days, snowy and snow-free runs on the hemlock decline with the existing hindcast-comparison tool

What this is: the design brief for one change. Written by the main Claude session, 4 December 2026.

## Benefit
Shows whether fitting snowy and snow-free days separately changes the modelled vegetation forcing of the
hemlock decline (northeast box, 6 to 4.5 ka), month by month, with the tool's existing checks, instead
of an unreviewed scratch script.

## Decisions on record (Chris, 4 December 2026)
- An unreviewed scratch script must not carry this result; Astra reviewed it
  (`2026-12-04_hemlock_scratch_review_codex_gpt6astra.md`, this branch).
- Chris approved a lean, properly designed comparison, and chose the route "Extend existing tool":
  let `tools/compare_cv_hindcasts.R` accept runs that differ in the albedo statistic (all days, snowy,
  snow-free), and compare each month across the runs that have it.
- July and August stay in: the snowy run has no July or August fits (Chris, 1 November); those months
  compare all-days with snow-free. "We don't just drop the snow-free model because the other model
  doesn't have days there."
- Snow weighting (combining s * snowy + (1 - s) * snow-free per cell and slice) is NOT part of this change.

## Runs (under /home/expert/Documents/contracting/Andria/paleo-RF-verify/), all loc100_linear, seed 1549466984
- all days: `50649fb/.rundirs/full-run-dalton`
- snowy: `85057e2/.rundirs/loc100-snowy-full` (10 months, no jul/aug; analysis$albedo$statistic = 'snowy')
- snow-free: `85057e2/.rundirs/loc100-snowfree-full` (12 months; statistic 'snow_free')
They share the model id, so the tool's run naming by model id must change for this case. Each run has its
own calibration table (different rows), so each has its own training range per month.

## What the tool does now that blocks this
`tools/compare_cv_hindcasts.R`: runs named by `analysis$calibration$model_id` (lines 117-120); settings
must differ in the model only (122-125); all twelve months (127); one calibration table and one training
hull for all runs (135-139); the same prediction rows (141-157) and forcing rows (171-190) in every run.
`R/hindcast_comparison.R` holds the shared arithmetic; tests in `tests/test_hindcast_comparison.R`.

## Asked of the design
Smallest change that gives the northeast hemlock table (and the forcing by period, if it comes cheaply)
for these three runs, each month across the runs that have it, with the step-sum (telescoping) check and
the check that saved predictions are the saved fit's. Say what to drop for this case rather than
generalise (e.g. the cross-validation limits table may not apply to snowy/snow-free). Files, and
+added / -removed lines, counting code, tests, spec and docs. Recommendations do not authorise additions
beyond Chris's approval above.

## Revision, 4 December 2026 (Chris)
Astra's first design (a snow-comparison mode inside `tools/compare_cv_hindcasts.R`, +455/-93) was
rejected. Chris: the code must be reusable and modular, as it has always been meant to be; whether the
comparison extends the existing tool or is a new one should make little difference, because both should
call the same reusable functions. Designs must be as simple as possible and must not over-engineer.
The brief's earlier request for "the smallest change to the tool" was the main session's framing error.

Asked of the revised design: the small functions (in `R/`, mostly `R/hindcast_comparison.R`, reusing
what exists) that both `tools/compare_cv_hindcasts.R` and this comparison need: reading a run's
products, the northeast hemlock-interval change per month on a given set of cells, the step-sum check,
the saved-fit check, the per-month common-cell rule. Then the shortest script that calls them for the
three runs. No modes, flags or options. Which existing lines of the CV tool move into those functions
(a refactor that must leave the CV tool's outputs byte-identical) and which lines are new; count the two
separately.

## Decisions, 4 December 2026 (Chris)
- Approved the agreed lean design of the reconciliation (`2026-12-04_hemlock_snow_comparison_reconciliation_codex_gpt6astra.md`).
- Approved the second forcing column from the fitted (deterministic) albedo, beside the saved forcing, using
  script 8's equation per cell, checked by reproducing the saved steps from the saved albedo (about +15 lines).

## Decisions after verification, 4 December 2026 (Chris)
- Merge approved (verification PASS, report `verification/2026-12-04_hemlock-snow-comparison_report.md`).
- Report both forcing columns (fitted and saved) side by side, unranked.
- No marking of weak rows: the coefficient's standard error suffices.
- The hemlock interval is 6 to 4.5 ka (the three steps ending 5500, 5000 and 4500 BP).
