# How the albedo model was chosen: cross-validation (first draft, for Chris to edit)

<!-- Drafted 29 Nov 2026 from: trunk worktree paleo-RF-wt/questions (chris-dev) and branch worktree
paleo-RF-wt/cv-folds; protocol 2 outputs in paleo-RF-verify/1d31cfc/.rundirs/cv2-holdouts/output/cross_validation_v2/.
Decisions of 29 Nov (protocol 2 chooses; far-cell check reported beside it; buffered protocol 3 not built) are
Chris's, as given in the drafting brief; they are not yet in a checked-in decisions file. -->

## Why a special cross-validation was needed

The hindcast predicts albedo for past land-cover mixes, some of which lie outside the range of the modern mixes the
model is fitted on, most of all in the northeast. An ordinary or purely geographic cross-validation tests the model
on mixes like its training ones, so it says little about the predictions that matter most.

Two problems had to be handled together. The first is generalising to unseen cover mixes: withheld cells must lie
outside the training range in the directions the past does. The second is spatial autocorrelation: neighbouring
cells have similar albedo, so a withheld cell with training cells next door can be predicted well for the wrong
reason. The design deals with the first directly, and with the second through which withheld cells are scored,
resampling in geographic blocks, and a separate check on distant cells.

## The candidate models

All candidates are generalised additive models of monthly albedo with a beta response and logit link, fitted
separately for each month, with smoothing chosen by restricted maximum likelihood. Each has an intercept and a
smooth term in elevation. They differ in two ways, crossed to give fifteen candidates:

- **The location term**, a smooth surface in longitude and latitude: absent, or with 12, 30, 100 or 500 basis
  functions. More basis functions allow a more detailed geographic pattern.
- **The cover term**: linear in evergreen and summergreen fractions (open land as reference), or a smooth surface over
  the three cover fractions with 50 or 200 basis functions.

The original model (model 8) has a location term of 500 and a cover surface of 200. Before any fit, each candidate's
number of coefficients was fixed (from 52 to 748), to rank them by simplicity.
<!-- protocol v2 s5, docs/cc/2026-11-06_cv_protocol_v2.md:58-83; R/model_registry.R:93-102 -->

## How the holdouts were built

Each cover mix is a point on a triangle with corners at pure open land, summergreen and evergreen. Each month's
modern mixes fill a region of this triangle (its convex hull); a past mix outside it is outside the training range,
and its distance outside (0.05 is roughly a five-percentage-point shift) is measured on the triangle. The
directions in which past mixes leave the modern region, weighted as described below, fall into three groups:

1. less evergreen, more summergreen (47% of the outside weight);
2. less open land, more summergreen (45%; this is the northeast's direction);
3. less summergreen, more open land (7%).

For each direction, every modern cell beyond the 80th percentile along it was withheld, everywhere and in every
month, and each candidate was fitted to the rest. A withheld cell is then outside its own training range much as a
past mix is outside the full one. Its error counts under the direction in which it lies outside that range, which
need not be its holdout's. A fallback cut (70th or 90th percentile) was allowed but not needed.
<!-- directions.csv (angles -68.8, 17.2, 156.5; shares 0.473, 0.452, 0.075); direction names as in
cv-folds/docs/cc/2026-11-24_cv_spatial_folds_review_reconciliation_fable.md:3; cut 0.8 in all 36 rows of feasibility.csv;
R/cross_validation.R:162-170; protocol v2 s3 -->

## Feasibility, fixed before any fit

A direction and month was testable only if enough training cells remained to fit the largest candidate and the
scored withheld cells lay in at least ten geographic blocks of 5 by 5 one-degree cells. A candidate with any failed
or unconverged fit was ineligible. All 36 direction-months were testable; one candidate (no location term, cover
surface of 200) failed one June fit and was excluded.
<!-- feasibility.csv (all TRUE); scores.csv cover_elev eligible FALSE; selection_notes.txt; protocol v2 s4 -->

## Weighting the score to the hindcast

The target is every past cell and time slice in
the forcing's latitude window (27 to 74 N), excluding the modern slice. Each slice and month received equal weight;
within a slice, cells were weighted by area times ice-free fraction. Only past mixes outside that month's full
modern range were kept. These were grouped by month, departure direction and distance outside the range (bands of
0 to 0.02, 0.02 to 0.05, 0.05 to 0.10, and 0.10 or more). The group weights were frozen before any fit and were not
redefined against each holdout's smaller training range. These outside-range mixes are 12.8% of the hindcast's
total weight; inside-range accuracy was reported separately and did not enter the choice.
<!-- R/cross_validation.R:66-100 (cv_target_weights); protocol v2 s2; 12.8% from
questions/docs/cc/2026-11-10_cv_protocol_v2_results_review_fable.md:128 (target.csv) -->

## The score

For each candidate, the squared error of predicted albedo was averaged within each group, giving each withheld cell
equal weight there, and the group averages were combined with the frozen target weights. Only withheld cells
**under 250 km from the nearest training cell** of their fold entered this selection score. The reason is that the
hindcast predicts at the fitted cells' own places; a withheld cell far from any training cell tests geographic
transfer as well as cover, and mixes the two. Groups with no scored cell were left unrepresented rather than filled
with another group's error; the represented share was 97.9% of the target weight.
<!-- R/cross_validation.R:31-33 (cv_scoring_rows), 207-235 (cv_score); scores.csv represented 0.979 -->

## Standard errors and the one-standard-error rule

Errors in neighbouring cells are not independent, so uncertainty was estimated by resampling whole 5-degree
geographic blocks 1,000 times, keeping a block's months and holdouts together and using the same draws for every
candidate. This gives each candidate's standard error of its paired difference from the best. Among candidates
within one such standard error of the best, the one with the fewest coefficients is chosen, an adaptation of the
one-standard-error practice in ecological model selection (Yates et al., 2023). These standard errors are a rule of
thumb, not calibrated uncertainty: 135 of the 1,000 resamples missed at least one group. Comparing fifteen
candidates also makes the winning score optimistic, by our judgement by about one standard error (about 0.002 in
albedo).
<!-- R/cross_validation.R:217-275, 350-370; scores.csv resamples_missing_a_group 135, selection_rmse_se 0.00228;
protocol v2 s6 (lines 99-107); Yates et al. 2023 passage in protocol v2 precedent table -->

## The result

The candidate with a location term of 100 and linear cover (`loc100_linear`) scored best, with a selection error
(root mean squared) of 0.049 in albedo, against 0.066 for the original model. No other candidate was within one
standard error, so the simplicity rule was not needed. The next best, the same location term with a cover surface of
50, was 1.2 standard errors behind. Models with no location term were far worse (0.14 to 0.15); location terms of
12 or 30 were 4.3 to 8.9 standard errors behind.
<!-- scores.csv; selection_notes.txt "Chosen: loc100_linear" -->

**The choice is fragile.** An independent review, reproduced by a second reviewer, found that 61% of the chosen
model's margin over the original model came from four blocks in western and interior Alaska (50 cells), where the
models with a location term of 500 predicted far too bright once neighbouring cells were withheld. Without those
blocks the rule returns the same model only because it is the simplest of four candidates within one standard
error, so the advantage of location 100 over 500 is not shown outside Alaska. With or without them, no location
term, coarse location terms and the original model's cover form all do worse.
<!-- questions/docs/cc/2026-11-10_cv_protocol_v2_results_review_fable.md:38-41, 79-114; Astra check
2026-11-10_cv_protocol_v2_results_review_check_codex_gpt6astra.md (reproduced the Alaska result) -->

## The far-cell check

*The check script was verified on 29 November 2026 (leader, choice, far score and the 93.9% share are among its pinned results); the monthly at-place shares and the margin shares come from its outputs.*

To ask whether the choice holds for new places, the saved predictions were rescored, without new fits, on withheld
cells **250 km or more** from training, with the same grouping, weights, block resampling and rule. All 36
direction-months were testable on far cells. The nearby score makes the choice; the far score is reported beside
it as evidence that the choice holds for new places, with the limits below.

- **Same leader, same choice.** `loc100_linear` again scored best and was chosen.
- **But the margin is thin.** The simpler candidates (location terms of 12 or 30) were 1.33 to 1.56 standard errors
  behind, against 4.3 to 8.0 for the same four models in the nearby score. Standard errors a third larger would have admitted a simpler model.
- **And it is concentrated.** Of the margin over the runner-up (location 100, cover surface 50), 91% came from the
  less-evergreen direction and 48% from one block in western Alaska (165 to 160 W, 65 to 70 N). The far score's
  weight is also thin: 527 of its 6,940 scored rows carry 58% of it. 153 of 1,000 resamples missed a group.

The check also measured how much of the outside-range target lies at a place where that month's full-data model was
fitted: 93.9% overall, 99.5% from March to September, and 77 to 81% from November to January. The shortfall is in the
winter months, when the calibration has no albedo in the far north, and mostly in the less-evergreen direction. So in
most months the hindcast's task is prediction of new cover at known places, which is what the nearby score tests;
far cells, which test new places as well, matter mainly in winter.
<!-- cv-folds/docs/cc/2026-11-26_cv_far_cells_check_reconciliation_fable.md:8-17, 56-59, 99, 106-112;
..._reconciliation_codex_gpt6astra.md:138-149, 165, 171; ..._review_codex_gpt6astra.md:64-69, 91;
..._review_fable.md:112-120, 174 (99.5% and 77-81%: from the check's output, accepted by Fable; Astra checked the
93.88% overall share and the December direction shares 53.7/97.3/99.4%). Note: 1.33 is loc30_tp50 and 1.56 is
loc12_linear; the 91%/48% shares are against loc100_tp50, not against the simpler models. -->

## What the method can and cannot show

It can show which candidate predicts best for modern cover departures near training, in the directions the past
takes, and that the choice survives rescoring on distant cells.

It cannot show what a cross-validation with a geographic buffer (training cells near each test cell also removed)
would choose, since that changes the fits themselves. Nor can it show historical albedo accuracy, accuracy for deep
departures in the northeast's direction near training (no such modern cell exists), or the sign of the northeast's
vegetation response. The far and nearby scores use different cells, so their difference is not a pure distance
effect.

The location term absorbs broad geographic patterns that cover and elevation do not explain. If these are climate,
chiefly snow, as Andria suspects, today's surface is carried unchanged into the past, and no test at new places can
judge that. The cross-validation sizes the location term for prediction; it does not establish what the term
represents or that it separates cover from latitude.

## Why the buffered design was not built

A third design was drawn up and reviewed: the same cover tails, split into geographic clusters, with every training
cell within 250 km of a tested cell also removed, at up to 2,160 fits against 540 for the method used. It was not built.
The far-cell check gave the same choice. Most of the target lies at fitted places, so a buffered test would be
harder than the hindcast's task in most months and could penalise the location term for the wrong reason; the
literature warns of this pessimism (Roberts et al., 2017; Trachsel and Telford, 2016). And the remaining gap, the
winter months beyond the fitted cells, is better stated as a limit. Its design and reviews remain on record.

The design follows published practice on withholding environmental extremes and spatially separated validation
(Telford and Birks, 2009; Trachsel and Telford, 2016), blocked cross-validation (Roberts et al., 2017), matching
validation distances to the prediction task (Meyer and Pebesma, 2022; 2021 [check]) and blocking tools (Valavi et
al., 2019 [check]). The reference checker has not been run on any of these.
<!-- Literature: cv-folds/docs/cc/2026-11-23_cv_spatial_folds_design_fable.md:21-31 and
2026-11-23_cv_spatial_folds_design_codex_gpt6astra.md:37-49 (passages read for Telford and Birks 2009 ss5-7,
Trachsel and Telford 2016 s2, Roberts et al. 2017, Meyer and Pebesma 2022; Meyer and Pebesma 2021 not re-read by
Fable; Valavi et al. 2019 read by Astra ss4-5, abstract only for Fable, "not checked" in Fable's reconciliation
line 82). Buffered design: 2026-11-24_cv_spatial_folds_review_brief.md:19-44. -->

## Open points for Chris

- The 29 November decisions are not yet in a checked-in decisions file; this draft states them as the method.
- Every far-cell number waits on the check script's verification; the 99.5% and 77–81% monthly shares were accepted by
  one reviewer only, and the 527-of-6,940 concentration likewise.
- The third reason for not building the buffered design (last paragraph but one) is my wording, not a recorded
  reason; please confirm or cut it.
- Should the paper quote the Alaska influence check (61%, four blocks) and the far-cell concentration (91%, 48%) as
  numbers, or describe them in words?
- How much of the location term's meaning (snow or climate) belongs here rather than in the discussion?
- Literature: Meyer and Pebesma 2021 and Valavi et al. 2019 are marked [check]; none of the citations has been through
  the reference checker.
