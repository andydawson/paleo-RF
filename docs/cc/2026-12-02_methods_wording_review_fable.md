# Review of the methods draft against the code (Fable, science reviewer, 2 December 2026)

Read only; nothing was run. I have not seen Astra's review, so nothing here is confirmed by a second reviewer.

- Draft: `/home/expert/Documents/contracting/Andria/paleo-RF-wt/plans/docs/cc/2026-11-29_methods_draft_from_code.md` ("L92" below means line 92 of it).
- Brief: `/home/expert/Documents/contracting/Andria/paleo-RF-wt/plans/docs/cc/2026-12-02_methods_wording_review_brief.md`.
- Code: worktree `/home/expert/Documents/contracting/Andria/paleo-RF-wt/plans` (chris-dev `50649fb`). Every `file:line` below is relative to that folder. "Changelog" is `docs/cc/changelog_single_config_migration.md`; "handover" is `docs/cc/2026-11-27_handover_to_laptop.md`; "refit log" is `docs/cc/2026-11-01_refit_runs_log.md`.

**Verdict.** The draft states the arithmetic correctly, but it is not yet safe to write the methods from: its run statement and model statements are out of date since 29 November, no run of the present configuration exists, section 3 contradicts section 4, one [open] line gives a wrong reason, and five open points are unmarked.

**Benefit.** Chris can write each methods sentence from a bullet that says what the code at `50649fb` does and what evidence shows it ran, and no more.

## Hand check

One month; glacier albedo 0.68; HadGEM3 kernel taken as -1.2 W m-2 per 1% albedo (as stored), CACK as +120 W m-2 per unit albedo; cell area 8.0e9 m2.

- **Cell A, retreat.** Older slice: ice fraction 0.6, vegetation albedo 0.25. Younger: 0.2 and 0.15.
  - Slice albedos 0.508 and 0.256; change -0.252.
  - Code (`R/differences.R:143-148`): vegetation part (1 - 0.6)(0.15 - 0.25) = -0.040; ice part (0.6 - 0.2)(0.15 - 0.68) = -0.212; sum -0.252. Agrees.
  - Forcing (`scripts/8_radiative.R:114, 138`): -0.252 x 100 x (-1.2) = +30.24; CACK -0.252 x (-120) = +30.24. A darker surface gives positive forcing with both. Agrees with L140.
  - All-or-nothing (`R/differences.R:169-174`): younger is vegetation, older is ice: 0.15 - 0.68 = -0.53, an ice step. Agrees with L125-126.
- **Cell B, advance.** Older 0.2 and 0.25; younger 0.6 and 0.15. Change 0.468 - 0.336 = +0.132.
  - First rule: vegetation -0.080, ice +0.212. Second rule (`:157-158`): vegetation (1 - 0.6)(-0.10) = -0.040, ice +0.172. Both sum to +0.132. Agrees with L144-155.
- **Three slices** (cell A with a middle slice at 0.4 and 0.20): pair totals -0.136 and -0.116 sum to -0.252, the end-to-end change. The vegetation parts sum to -0.050, not the end-to-end split's -0.040. Totals telescope; the parts do not. L168 does not say this.
- **Aggregation** (`scripts/9_forcing_barplot.R:170-179`), cells A and B: domain mean (30.24 - 15.84)/2 = 7.20 W m-2; global equivalent 14.40 x 8.0e9 / 5.101e14 = 2.26e-4 W m-2. Agrees with L170.
- **Readvance rule** (`R/differences.R:47-53`), fractions youngest to oldest 0, 0.5, 0.3, 0.1: slices 2 and 3 are flagged and become 0.15 and 0.30, both from the original values. The result still has a readvance (0.10 to 0.30). The rule replaces the younger slice of the pair and need not remove the readvance.

## Useful deletions first

1. **L13, "Discrepancy to resolve".** Resolved on 29 November (`config.R:84`). Remove (-1 line).
2. **L92, "Prediction model as configured (mod8)".** Merge into L93 (-1). Wording under finding 2.
3. **L215, far-cell "[open] Not yet verified, and not on the trunk".** No longer true. Remove (-1).
4. **L216, "Not built".** Not a method. Chris's decision keeps the design on record in the decisions file (`docs/cc/2026-11-26_cv_spatial_folds_decisions.md:30-31`). Remove (-1).
5. **L176, coarse differences.** They feed maps and the rebuilt EGU slide, which Andria does not want pursued (`docs/cc/questions_for_andria_scientific.md:1115-1117`). Remove (-1).
6. **L53-55, "Land-cover products (MODIS)".** It says what is not used, and L55 repeats L43. One clause in the "Land" bullet would do (-3).
7. **Results inside the methods bullets:** L202-205, L210-212 and L156. They are results, copied from reviews and the changelog (L260 says so), and the forcing figure comes from a model 8 run (finding 14). Move them to a results note once the full run exists (-8). This is question 1 below.
8. **L94, "8 threads".** Not a method (`R/model_registry.R:118-120` says so). Remove two words.
9. **Question ids given without a file reference** (L128, L142, L173, L246-248). Replace each with the file and line, or the question's heading in words (0 lines).
10. **Andria's quoted phrases at L84 and L248.** Paraphrase; the methods do not need them (0 lines).

## Findings, worst first

### Blockers

**1. No run of the present configuration exists; the run statement says otherwise (L10-12).**
- Evidence:
  - `config.R:84` now sets `loc100_linear`.
  - `docs/cc/verification/2026-11-29_model-default-loc100.R:1-4`: "No pipeline script runs ... the full run will exercise the default".
  - `docs/cc/verification/2026-11-21_gate-final-full.R:1-8`: that run used `config.R` as it stood at `d0ed354`, with model 8 and no seed set.
  - `docs/cc/verification/2026-11-07_cv2-winner.R:3, 13-15`: commit `1d31cfc`, model set by override, seed 1549466984.
- The 7 November run predates the ice-source setting, the second split rule and the 10 to 11.5 ka label (changelog `:1992-1996`). The records say none of these changes the headline numbers, but no run has confirmed that.
- Consequence: a sentence saying the final configuration "was run" would be false.
- Corrected wording (replaces L10-13; -1 line):
  - "The present configuration (`config.R` at `50649fb`: prediction model `loc100_linear`, old ice raster, random seed) has not been run. The default model was changed on 29 November and checked by configuration tests only (`docs/cc/verification/2026-11-29_model-default-loc100_report.md`)."
  - "Two earlier full runs of scripts 1 to 10 stand nearest to it. One at `d0ed354` used the then-default model 8; its seed is in its run records, which are not in git. One at `1d31cfc` used `loc100_linear` by override with seed 1549466984, before the ice-source setting, the second split rule and the 10 to 11.5 ka label existed. Neither compares numbers with a saved reference."
  - "Each number below names the configuration it was measured on."
- What settles it: the full run on Chris's list (handover `:80`), with its realised seeds quoted.

**2. The prediction model is described as model 8 (L13, L92, L224); the brief knows this.**
- `README.md:35` and `:99` also still say "model 8 by default".
- Corrected L92-93, as one bullet (-1 line): "**Prediction model (`loc100_linear`, the default since 29 November):** `s(x, y, bs = "gp", k = 100) + s(elev, k = 50) + ET + ST`, fitted by REML. That is a Gaussian-process smooth of longitude and latitude in degrees with basis size 100, a smooth of elevation, and evergreen and summergreen cover as straight-line terms on the logit scale, with open land as the reference. Model 8 (location basis 500, a 200-basis smooth of the three covers), chosen by hand in the original analysis, stays in the legacy configuration. Sources: `config.R:69-73, 84`; `R/model_registry.R:33-34, 80-81`; `scripts/4_calibration_model.R:93-103`."
- Corrected L224, first sentence: "**[open]** Andria has been asked whether she accepts this basis for the choice, or would keep model 8 and show the chosen model as a sensitivity (`questions_for_andria_scientific_from_2026-10-20.md:358-360`). Meanwhile `config.R` uses `loc100_linear` (Chris, 29 November)."
- Corrected L209-215 (-2 lines): "**Far-cell check, reported beside the choice (it does not choose):** `tools/check_cv_far_cells.R` scores the saved predictions on withheld cells 250 km or more from training, with no new fits. Verified at `b140008` (`docs/cc/verification/2026-11-29_cv-far-cells-4_report.md`): with the distance test reversed it reproduces the nearby scores exactly, the far score agrees with a second calculation, it picks the same model, and 93.9% of the past outside-range target lies at a fitted cell's own place. Two figures come from the first run of 26 November, were read by one reviewer and are not pinned by the verification: the nearest simpler model is 1.33 standard errors behind on far cells (4.3 or more on nearby cells), and 153 of 1,000 resamples missed a group (`docs/cc/2026-11-26_cv_far_cells_check_reconciliation_fable.md:15, 56, 111`)."

### Should-fix

**3. Section 3 says the pipeline does not interpolate in time; section 4 describes it doing so (L110-111 against L121).**
- The readvance rule replaces a slice's ice fraction by the mean of its two neighbouring slices (`R/differences.R:47-53`).
- The old raster's interpolation "to the slices" is interpolation in time, but L110 files it under space.
- Script 7a re-projects each ice band before reading it (`scripts/7a_alb_diff_full.R:72-78`).
- Three inputs are aggregated to cells by repository tools.
- Corrected wording (+1 line):
  - "**In space:** the pipeline interpolates nothing in space. Upstream, the land-cover product is interpolated (Dawson et al. 2025). Tools in this repository aggregate three inputs to the 1 degree cells: MODIS albedo (land pixel-days), elevation (area-weighted mean of non-sea pixels) and the NADI-1 ice fractions (area share). Kernels and ice fractions are read at each cell centre, the ice band after re-projection to WGS84."
  - "**In time:** albedo is hindcast at each slice and differenced between consecutive slices. Two steps are interpolation in time. The old ice raster was interpolated to the slices upstream by an unknown method [open]. The readvance rule replaces a slice's ice fraction by the mean of its two neighbours (section 4). NADI-1 snapshots are matched by age, and its 1 ka ice is carried to 500, 200 and 50 BP."

**4. The month-weighting [open] gives a wrong reason, and the missing-value rules are absent (L165-173).**
- Insolation is already inside each month's kernel, so weighting months by it would count it twice. Only month length is ignored: a 31-day month should weigh 0.0849 against 0.0833, February 0.0767.
- The code averages over the months that have a value (`scripts/9_forcing_barplot.R:173-175`). CACK has none in polar night, so its mean there is over ten or eleven months while HadGEM3 and CAM5 use twelve. The script's own note puts this at 216 northern cells (`:99-106`); I did not verify that count.
- Corrected steps:
  - "2. A cell-month with no row for some pair of a period is dropped for that period. Within 27 to 74 N every cell has all 25 slices, so at present this drops nothing (`questions_for_andria_scientific.md:1194-1201`)."
  - "3. Forcing is summed over the pairs of a period; a pair with no value makes that cell-month's sum missing. Totals telescope to the change between the period's two bounding slices. The vegetation and ice parts are sums of step-by-step shares and do not telescope."
  - "4. Months are averaged with equal weight over the months that have a value. CACK has no value in polar night, so there its mean covers fewer months than HadGEM3's and CAM5's."
  - "5. (add) A cell with no value in any month is left out of the domain mean and adds nothing to the global-equivalent sum."
  - "**[open]** Equal month weights ignore month length, an effect of a few per cent at most. Insolation needs no weight: it is already in each month's kernel."
- +2 lines. The same phrase in `scripts/9_forcing_barplot.R:102` should be corrected: a comment-only edit, 0 net lines.

**5. Kernels: three points are unmarked (L73-80, L140).** Add (+3 lines):
- "The same monthly kernel is used for every slice. Holocene changes in insolation, cloud and atmosphere are not included. [open: asked and not answered, `questions_for_andria_scientific.md:954-959`]"
- "**[open]** Whether each kernel is read at the right place has not been checked independently. CACK is read as a bare array, transposed, flipped and indexed by longitude and latitude + 90 (`scripts/8_radiative.R:37-50, 87-91`). Every cell returns a value, which is consistent with a correct reading but does not prove it (`questions_for_andria_scientific.md:940-947`). Chris chose on 20 November not to add a spot check (changelog `:2257-2261`)."
- "The Holocene values are instantaneous top-of-atmosphere shortwave forcings from surface albedo change. The IPCC values are effective radiative forcings. Chris decided on 14 October that the paper distinguishes the two (`questions_for_andria_scientific.md:1130`)."

**6. "Convergence is checked" overclaims (L94).**
- Script 4 prints a line per fit and never stops on a failure (`scripts/4_calibration_model.R:48, 101`). The seven experiments print nothing (`:82-83`).
- Corrected wording (+1 line): "**Fitting controls:** at most 500 fitting-loop steps. For each ladder fit and the prediction fit, script 4 prints whether the loop stopped before its limit and whether the smoothing-parameter optimiser reports full convergence. It does not stop on a failure. In the main refit of 1 November, model 7 reached the limit in six months; refitted at 2,000 steps its AIC moved by at most 2.2 (refit log `:32-43, 111-116`). No convergence record for the `loc100_linear` prediction fits is cited here."
- Missing evidence: script 4's log from the run of 7 November.

**7. The evaluation is in-sample, and its citation points at the wrong lines (L97).**
- Corrected wording: "**Evaluation (in-sample):** at the calibration cells themselves, script 5 compares 100 simulated draws per cell with the observed albedo of each month. It reports the correlation between the draws' median and the observation, the 2.5% and 97.5% quantiles of median minus observed, and the share of observed cells lying strictly inside the draws' 2.5 to 97.5% range. This checks the fit and its estimated scatter, not prediction at new cells or new cover (section 6). Sources: `scripts/5_calibration_eval.R:140-165, 193-232`; changelog `:1455`."

**8. Uncertainty: the forcing depends on the seed, and "reported" overclaims (L119, L230-244).**
- The vegetation albedo behind the forcing is the mean of 100 draws (`scripts/6_prediction_model.R:55-58, 72-74`; `scripts/7a_alb_diff_full.R:124`). The default seed is "random" (`config.R:95`).
- Add (+2 lines): "The mean of 100 draws estimates the fitted mean with a Monte Carlo error of the draws' standard deviation divided by 10, per cell, slice and month. With the default seed the forcing therefore differs slightly from run to run; a run repeats exactly only with its recorded base seed. The size of this error in the period forcing has not been measured."
- Replace "Spreads reported instead" with what was run:
  - three kernels, forcing variants and split rules: every run;
  - ice reconstruction: runs of 18 November on model 8's hindcast. The old-raster totals there (4.13, 4.96, 1.51; changelog `:2002-2003`) equal run 1's (refit log `:151-153`);
  - albedo versions and the snowy and snow-free statistics: runs 2 to 7, model 8 (`results/run7-snowy/config_used.R:8-10`);
  - model versions: three pipeline runs of 5 to 7 November;
  - glacier albedo 0.50 and 0.80: not configured, not run.
  - None has been run with the present configuration.

**9. The readvance bullet does not say which slice is replaced, and "smoothing" suggests readvances are removed (L121-122).**
- Corrected wording: "**Readvance rule:** where a cell's ice fraction is larger at a slice than at the next older slice, that slice's fraction is replaced by the mean of the fractions at the slices on either side of it. Every replacement is computed from the original values in one pass. The series is not made monotone: with the old raster 186 cell-pairs have growing ice before the rule and 228 after it, 75 of them created by it. The adjusted fractions are used throughout, including the headline."
- By my arithmetic the rule removes 33 (186 - 33 + 75 = 228).
- State the cell set: another record gives 2,844 cell-month-pairs after the rule, which is 237 cell-pairs (`questions_for_andria_scientific.md:858-860`).

**10. Snowy and snow-free calibrations (L44-45, L95, L98-101).**
- **Year weighting.** "Years weighted equally" holds for all days only. Add to L45 (+1 line): "For the snowy and snow-free values each year's mean is weighted by that year's share of such days, so that the parts mix back exactly to the all-days value (`tools/prepare_bluesky_albedo.R:529-536`)."
- **Why run 7 leaves out July and August.** Add to L99: "Script 4 stops any month with fewer rows than the largest registered model has coefficients (748, model 8), whichever model predicts. July has 470 snowy cells and August 360 (`scripts/4_calibration_model.R:32-36`; refit log `:19-23`). Both runs used the code at `837f2d3`."
- **L101.** "Because the data do not support it" reads as if snow had no effect. The note says the data "are not good enough to support it" (handover `:67-68`).

**11. Cross-validation wording (L186, L201).**
- **L186.** The equal weight is set before the outside-range cells are picked out (`docs/cc/2026-11-06_cv_protocol_v2.md:32`; `R/cross_validation.R:66-87`). Corrected: "Every historical slice and month first gets the same total weight, shared among its cells by area times ice-free fraction. The target then keeps only the outside-range cell-slices with those weights, so a slice with more outside-range area weighs more."
- **L201.** 1549466984 is the base seed (`tools/cross_validate_albedo.R:31`). The resampling uses a seed derived from it (`:33-34`), recorded as 1978221365 (`docs/cc/2026-11-26_cv_far_cells_check_reconciliation_fable.md:17`).

**12. "The two ice sources disagree" will be read as old raster against NADI-1 (L70).**
- The record means the land-cover product against the forcing's ice fractions.
- Corrected wording: "**[open]** The land-cover product flags no ice at 50, 200 and 500 BP, while the ice fractions used for the forcing (old raster and NADI-1 alike) keep the 1 ka ice there. With the old raster 28 cells are more than half ice and 156 have some. No ice change enters the forcing over those slices; the vegetation change in those cells is weighted by their ice-free share. Whether today's ice should be the 1 ka ice is with Andria (`questions_for_andria_scientific.md:630, 749-753`)."

**13. Unequal period lengths are an open question that is not marked (L166).**
- Add (+1 line): "**[open]** The periods are 450, 1,500, 2,000 (four times) and 1,500 years long, and each bar is the total change over its period, not a rate. Whether to use a fixed reference slice or a rate has been asked and not answered (`questions_for_andria_scientific.md:1132-1136`)."

**14. The split-rule figure lacks its configuration (L156), if it is kept.**
- "0.0003 W m-2" is a study-area mean with HadGEM3, from the model 8 runs of 18 November (changelog `:2002-2005`). It has not been measured with `loc100_linear`.

**15. Records.**
- Two standing questions for Andria are still not in the questions file, noted since 24 November (far-cell reconciliation `:125`; handover `:92-94`): which claim the choice of model should support, and whether the location term stands for climate. `AGENTS.md` requires entering them at once. About +6 lines in `docs/cc/questions_for_andria_scientific_from_2026-10-20.md`, documentation only.
- `README.md:35, 99`: "model 8 by default" should read `loc100_linear` (0 net lines).

### Nits

- **L96.** "Nested-in-spirit" is unclear. Use the registry's words: models 2 to 5 each add a term; 6 to 8 replace the cover terms with one joint smooth (`R/model_registry.R:16-18`). Cite changelog `:1146-1151` for "conditional AIC" and gloss it.
- **L41.** Gloss the quality codes: the even codes are full inversions; 2 to 6 also flag a filled band (`docs/cc/2026-10-15_albedo_rebuild_design_fable.md:121-124`).
- **L47, L60, L80.** "Configured" is used for values that are selectable but not the default, against the draft's own definition at L6. Say "can be selected".
- **L79.** AR6's "land use" value of -0.20 combines surface albedo and irrigation, so "land-use albedo" is loose. This is from my memory of AR6, not checked.
- **L112.** Say that the modern slice is hindcast too: the 50 BP albedo in the differences is the model's prediction, not the satellite value.
- **L24.** Add the two young bins: 200 BP is 1600 to 1850 CE; 500 BP is 1250 to 1600 CE (`docs/cc/questions_for_andria_general.md:35-37`).
- **Counts a methods section needs and the draft lacks.** Rows fitted per month in the main refit: January 1,726, February 2,397, March 2,806, April to September 2,808, October 2,662, November 1,866, December 1,416 (refit log `:29-31`). To be recomputed on the full run.
- **Jargon to gloss once:** "hull on the cover triangle", "departure direction", "anchor", "protocol 2".

### Stale citations

| In the draft | At `50649fb` |
|---|---|
| Every `config.R` line from 69 on | One line later (model 83 becomes 84; domain 114 becomes 115; threshold and method 132, 139 become 133, 140; variant 163-171 becomes 164-172; and so on). Lines up to 67 are unchanged. |
| `config.R` MD5 in the header | The file changed; recompute. |
| Handover `:33-38`; `:57-58, 80`; `:59-60`; `:61-64`; `:84-86` | `:41-46`; `:65-66, 88`; `:67-68`; `:68-72`; `:86-87, 92-94` |
| `tools/cross_validate_albedo.R:30` | `:31` |
| Changelog `:2003-2004` | `:2004-2005` |
| `scripts/5_calibration_eval.R:22-56` | `:140-165, 193-232` |
| Refit log `:19, 214-230` | Add `:128-156` for run 2 and `:24` for the code version. |
| Far-cell tool and decisions cited "on branch" with commits | Both are on the trunk. |

Every other citation I opened says what the bullet says.

## What the verification misses

The draft checked that cited lines exist; it recomputed nothing. Four one-line assertions would fit the full run's verification spec, using its existing `checks` field. They add no mechanism and are for Chris to accept or decline.

1. **Totals telescope.** Per cell, month and period, the summed partial-ice change equals the mixed albedo at the younger bounding slice minus that at the older, using the adjusted fractions in the table.
2. **Sign.** Every row with a negative albedo change has forcing of zero or more with each kernel, and zero change gives zero.
3. **Ice fractions.** Those in script 7a's table equal the raster's own cell values at the cell centres. This covers the re-projection at `scripts/7a_alb_diff_full.R:72-78`.
4. **Seed.** The same base seed twice gives identical forcing. Two different seeds give the size of the Monte Carlo error, which finding 8's sentence needs.

Already covered: both splits add up to the total (`tests/test_differences.R:137-144`; `tools/check_ice_split.R`).

## Questions for Chris or Andria

1. **Chris: should the methods bullets carry results?**
   - Options: (a) methods only, with results in a separate note once recomputed on the full run; (b) keep them, each labelled with its configuration.
   - Meanwhile the draft mixes them.
2. **Chris, then Andria: does the paper still report the eight-model AIC ladder and the seven location, elevation and cover experiments?** The prediction model is no longer one of the eight.
   - Options: (a) leave them out of the methods; whether script 4 keeps fitting them by default is a separate later decision; (b) keep them as a supplementary comparison, saying it does not contain the chosen model.
   - Meanwhile script 4 fits them on every run. They are 15 of its 16 fits a month, and script 4 took 1,229 and 1,385 minutes in the two full runs.
3. **Chris: should the forcing use the mean of 100 draws or the fitted mean?**
   - Options: (a) keep the draw mean, fix and quote the seed for the paper's run, and state the Monte Carlo error; (b) use the fitted mean in the current configuration, which is a new setting needing his approval and a verification; (c) 1,000 draws, already an open question, which cuts the error by about a factor of three.
   - Meanwhile: draw mean, random seed.
4. **Chris, for the snow plan: is the July and August stop still wanted?** With `loc100_linear` (151 coefficients) those months have enough snowy rows for the prediction fit, but the run still stops because of the 748-coefficient rule. I raise it only because the methods must give the reason. Meanwhile the run stops unless those months are left out.

## Not worth doing

- **A methods sentence on the readvance fault in the youngest pair** (`R/differences.R:19-23`). Both ice sources carry the 1 ka ice to 50 BP, so the three youngest pairs cannot readvance. It has not happened, and the tests record it.
- **Explaining how `bam` applies REML inside its fitting loop.**
- **A count of albedo values floored from zero.**
- **Correcting each `config.R` citation by hand.** The refresh regenerates them.
- **A new defined status word for "selectable but not the default".** Plain words in three bullets do it.
- **Re-proposing the kernel-position spot check.** Declined on 20 November; finding 5 only marks it open.

## Fit with the simplicity rules, and line cost

- Nothing here adds a guard, option, status word, document type or dependency.
- Draft: about 19 lines removed and about 12 added, so about 7 fewer.
- Outside the draft: about 6 lines added to the questions file, and three zero-net edits (README twice, one script comment).

## Not checked

- **Any number.** Nothing was run.
- **Git history.** I could not confirm that `R/` and `scripts/` changed between `d0ed354` and `50649fb` only as L11 says, nor read `config.R` and the handover as they stood at `eb2f2e0`.
- **MD5 sums.**
- **Contents of the binary inputs.** The 200 draws, the kernel units and dimensions, and the ice raster's projection are taken from the README (`:223-225`), the questions file (`:886-921`) and tool headers.
- **What gratia's `simulate()` draws.** Taken from the questions file (`:74-103`).
- **The 18 November ice runs' prediction model.** Inferred from matching totals, not read from their saved configuration.
- **`docs/cc/2026-11-29_cv_method_writeup_draft.md`.** Not in the packet; it may overlap section 6.
- **Dawson et al. 2025 itself.**

Files read in whole or part: about 60. Tool calls: 95.
