# Adversarial review: snow maps and snowy/snow-free weighting (design by Astra, 2 December 2026)

Repository paths below are relative to the worktree `/home/expert/Documents/contracting/Andria/paleo-RF-wt/plans/`; paths outside it are given in full. "Design" is `docs/cc/2026-12-02_snow_plans_design_codex_gpt6astra.md`. Nothing was run, edited or created.

**Verdict.** Do not build as written. The mixing arithmetic and the two citations hold, but the plan leaves out three parts of the snow plan Chris decided on 19 October and has kept since, its rule for missing weights would change annual means in the far north, and about a quarter of its code and tests build things a no-refit mixture cannot use or guard cases that cannot occur.

**Benefit.** The hindcast albedo would be a stated mix of the snow-free and snowy calibrations weighted by observed snow cover; if the weights stay an input, the same step gives the varied-snow hindcasts the two calibrations were made for.

## Answers to the eight points

1. **Decision.** The letter of 4 November is kept: runs 2 and 7, MOD10CM, draw by draw, July and August snow-free, scripts 7 to 10, no refit. But that record keeps the 29 October plan, whose item 1 says "The plan of 19 October is live" (`docs/cc/2026-10-29_refit_plan_decisions.md:15`). Three parts of that plan are missing (finding 2), and one new rule is not flagged as new (finding 1).
2. **Numbers and citations.** I re-derived every number and opened every cited file and line. All are right except the items in findings 3, 4, 5 and 9. The list is under "Checked and found correct".
3. **Past snow.** Holding weights at modern values is defensible for the stated claim, and its precedent is real and correctly described as far as the stored passages go. The "later" scheme is overstated, the temperature scheme is rightly declined, and Chris's own decided shift test is not mentioned. Apart from the flag share, none of the data is in the repository.
4. **Download.** The count and naming arithmetic are right. The route, who downloads, the checksum source and the saved file list are missing (finding 10).
5. **Minimum support.** The rule cannot change a no-refit mixture, is proposed without the counts, and costs more than stated (finding 4).
6. **Maps.** Adding them to script 2 is not reuse (finding 5).
7. **Simpler.** See "Useful deletions first" and "The mixing step: two shapes".
8. **Lines.** About 340 lines of code and tests instead of 467, on the design's own basis. The 345 document lines cannot be checked.

## Hand check

No mixing code exists, so I checked the design's fixture against the existing lines and added four cases it did not work.

- **Design's fixture, re-derived: all agree.**
  - Cell A (weight 0.25): mixed draws 0.30, 0.35 then 0.325, 0.375; change +0.025.
  - Cell B (weight 0.50): 0.40, 0.60 then 0.30, 0.50; change -0.100.
  - Forcing -5 and +20 W m-2 with a kernel of -2 per 0.01 (`scripts/8_radiative.R:105-127`), and the same with CACK +200 per unit and its minus sign (`:129-139`). Darkening warms.
  - Domain mean 3.333; global equivalent 1.9604e-4 (`scripts/9_forcing_barplot.R:173-179`).
  - Ice advance 0.2 to 0.4, glacier 0.68: 0.396 to 0.482, split 0.020 + 0.066 (`R/differences.R:143-148`).
- **The tail is linear in vegetation albedo when weights do not change with time.**
  - Cell A through the two source runs separately: snow-free means 0.20 to 0.30, snowy 0.70 to 0.50.
  - Snow-free run: vegetation 0.10 x 0.8 = 0.080; ice (0.30 - 0.68) x (0.2 - 0.4) = 0.076; total 0.156.
  - Snowy run: -0.20 x 0.8 = -0.160; (0.50 - 0.68) x (-0.2) = 0.036; total -0.124.
  - 0.75 x (0.080, 0.076, 0.156) + 0.25 x (-0.160, 0.036, -0.124) = (0.020, 0.066, 0.086), the mixture's own values.
  - Forcing: 0.75 x (-31.2) + 0.25 x (+24.8) = -17.2 = 0.086 x 100 x (-2).
  - So every row of script 7a's and script 8's tables for the mixture equals (1 - w) x run 2's row + w x run 7's row. This also holds for the all-or-nothing variants (`R/differences.R:169-171`) and the second split (`:157-158`).
- **Mean.** The mean of mixed draws equals the mix of the means: 0.75 x 0.20 + 0.25 x 0.70 = 0.325. The forcing uses only this mean (`scripts/7a_alb_diff_full.R:104, 124`; `docs/cc/2026-11-29_methods_draft_from_code.md:119`).
- **A missing month.** Take ten monthly period sums averaging 6.0, with December and January at 0 because the HadGEM3 and CAM5 kernels are 0 in polar night (`scripts/9_forcing_barplot.R:103-106`). The annual mean is 60/12 = 5.0. If those two months are missing instead, it is 60/10 = 6.0 (+20%). With November (0.3) missing too, it is 59.7/9 = 6.63 (+33%).
- **Spread.** With independent draws of sd 0.04 each: weight 0.5 gives 0.04 x sqrt(0.5) = 0.028; weight 0.25 gives 0.032; weight 0 or 1 gives 0.040.

I looked for an error in the mixing formula, signs, kernel scaling, area weighting and the ice split and found none. The tail scripts are not changed by this plan. The mixing draws no random numbers and cannot move the random stream, provided the `simulate()` call and its seed (`scripts/6_prediction_model.R:55-58`) are untouched.

## Useful deletions first (from the plan; existing code has none I could find)

| Deletion | Design lines | Line effect | Finding |
|---|---|---|---|
| The separate source reader | `:111-118` | about -100 | 3 |
| Panel-support columns and threshold | `:122-138` | -70 | 4 |
| Script 2 as map maker, and mixture captions in script 7 | `:11, :36` | -75, replaced by about +40 | 5 |
| Endpoint branches and the key join | `:93-105` | about -15 | 8 |
| Re-tests of the unchanged tail | `:259` | about -15 | below |
| One of the two valid-sub-cell columns | `:67` | -2 | nit |

The tail re-tests are already covered by `tests/test_differences.R:101, 118-123`, `tests/test_forcing_components.R:43` and `tests/test_forcing_breakdown.R:34`.

The README's removal candidates (`README.md:292-297`) gain one reason: `data/tmax_GCM.csv:2-4` shows the climate tables are not on the cell centres as well as undated. Removing Andria's files is her call.

## Findings, worst first

**1. Blocker until counted: "missing weight gives a missing mixture" (design `:103`).**
- **What.** MOD10CM has a night code (`docs/cc/2026-11-04_snow_mixing_design_codex_gpt6astra.md:66`), so weights are likely missing in northern winter. How far south and in which months I cannot verify here; my own estimate from the sun's height is north of roughly 62 to 64 N in December.
- **Consequence.** Today every cell has twelve months and dark months count as zero (`docs/cc/questions_for_andria_scientific.md:251-253`; `scripts/9_forcing_barplot.R:103-106, 173-175`; `R/forcing_breakdown.R:43-48`). The mixture would be the first run to break this. It would do so at the latitudes that carry the early-Holocene forcing, raising those cells' annual means by 12/n (hand check). Its totals would not be comparable with runs 1, 2 or 7.
- **What the design does.** It names the mechanism (`:244-245`) but only proposes to disclose it.
- **Check.** Before any run, count missing weights by month and 10-degree band beside where the kernel is zero. Then require the mixture and its control to have forcing on the same cell-months. Script 10 already prints this (`valid_area_m2`, `R/forcing_breakdown.R:34-37, 51`).
- **Lines.** A fill rule (for example the snowy prediction where the product says night) is about +3 lines and removes the design's +40 "missing-summary" item. It is a new rule for Chris to approve (question 4).

**2. Blocker for the claim that the plan implements the decision; the fix removes lines.**
- **Evidence.** Chris, 19 October (`docs/cc/questions_for_andria_scientific.md:358-363`):
  - "today's share should come close to the all-days calibration (... the gap is measured as a check)."
  - "Then vary the share away from today's (amount and melt timing) as the snow-shift test, without refitting."
  - "Where a cell-month has no snow-free days the share is 1."
  - "with a literature check first of the shift sizes."
- **More evidence.** 29 October: "with the share of snow-flagged albedo retrievals compared beside it" (`docs/cc/2026-10-29_refit_plan_decisions.md:47`). The brief: the calibrations "exist so that the hindcast can be run under varied or increased snow" (`docs/cc/2026-12-02_snow_plans_brief.md:15-16`).
- **What the design does.** "The weight product and its period are fixed for this implementation" (`:109`). The flag share is kept only as a map and a "fallback candidate" needing separate approval (`:38`). There is no gap check, no shift test, and no word on the share-1 rule.
- **Consequence.** Only the modern-snow case is delivered. The decided comparison and test become later code changes.
- **Fix.** Let the mixing step read its weights as a table (x, y, month, one column) chosen by one setting, the way `ice$fraction_source` picks an ice file (`config.R:124-132`; `R/paths.R:57-62`). The flag share (in the repository now), MOD10CM and any shifted table are then the same code. The gap check against run 1 (all days, model 8, same seed: `results/run1-main/config_used.R:7-10`) needs no download. About 0 net lines.
- **Still open.** The shift sizes. No literature check is recorded. The ±0.1 and 0.2 at `docs/cc/2026-10-15_snow_and_water_masking_codex_gpt6astra.md:140` are that review's example, not a published value.

**3. Should-fix, about -100 lines: the "necessary" source reader (design `:111-118`).**
- **Evidence.**
  - `check_producer()` reads the current run's records (`R/run_manifest.R:166`), and `read_input()` stops on a file outside the run (`R/paths.R:195-202`). So "reuse `check_producer()`" means changing the manifest core.
  - The rule is not specified. Against today's configuration the saved runs differ in six settings besides statistic and months: coarse ages, slice alias, ice source (absent), sensitivity variants, model and seed (`results/run2-snowfree-2/config_used.R:8-21` against `config.R:84, 95, 104-109, 132, 187-190`).
  - Both source runs were themselves assembled with stale inputs allowed (`config_used.R:26` in both; "104 stale input(s) allowed", `results/run2-snowfree-2/runs/5_calibration_eval/20261103T164620.708Z_8017.md:9`).
- **Fix.** About ten inline lines with functions that exist:
  - `load_config(path, fill_missing = TRUE)` for each source;
  - the two source configurations identical except `albedo$statistic` and `months`, compared with each other (the pattern of `tools/compare_cv_hindcasts.R:122-125`);
  - each file's MD5 against its own run's script-6 record with `read_manifest()`;
  - `run_record()` of both.
- **Why keep the settings comparison.** The repository now holds three snow-free runs (2, 4 and 6) that differ only in retrieval version. Mixing the wrong pair would give wrong numbers silently. It is a new check for Chris to approve.

**4. Should-fix, -70 lines, about +10: panel-support columns and threshold (design `:122-138`).**
- **No effect.** The design says itself that with no refit the rule changes no prediction.
- **Proposed blind.** The counts were never inspected. One "equivalent day per land pixel" is tens of thousands of pixel-days (the table's first row has 48,040 land pixels). The decision worried about "a few pixel-days".
- **Under-costed.**
  - It needs the cell step rerun over 4,484 monthly files. The 236 GB folder is present on this machine by spot check (36 files) but was left out of the laptop transfer (`docs/cc/2026-11-27_handover_to_laptop.md:131, 157-161`).
  - It rewrites the committed table, whose MD5 is pinned at `tools/check_cover_contrasts.R:63, 65, 67`.
  - It edits a script whose own rule requires a recorded equivalence check after any edit (`tools/prepare_bluesky_albedo.R:95-101, 172-193`). The method used so far, a comment-only comparison, cannot cover a code edit.
- **Simpler.** From existing columns, report:
  - whether the panel is present or absent;
  - approximate panel days, `full_75_days x full_75_share_*` (exact when a cell's yearly day count is constant);
  - the share of mixture weight on cells without the panel, by month and region. The runs log asked for this (`docs/cc/2026-11-01_refit_runs_log.md:229-231`).
- **Note.** That last number matters more for varied-snow runs than for modern snow.

**5. Should-fix: maps in script 2 are not reuse (design `:11-23`).**
- **Evidence.** Script 2's map block draws the calibration cells after the ice mask, for the selected statistic (`scripts/2_calibration_lct_bluesky.R:44-54, 199-225`). The design wants raw cells, other columns, two other scales and missing shown apart from zero. So only `R/map_helpers.R` is reused, and that works from anywhere.
- **Costs of the script-2 route.**
  - A pipeline step whose behaviour depends on whether a file exists ("conditional inclusion").
  - More figures in every run.
  - A byte-identity check of the calibration table (`docs/cc/2026-10-08_single_config_regression_contract.md:40`).
- **Captions.** Script 7 has no captions and cannot know a run is a mixture without a new setting. This is not costed.
- **Established home.** `tools/plotting/` ("A diagnostic, not a pipeline step", `tools/plotting/plot_training_support.R:7-9`).
- **Lines.** About +40 for a figure tool, or about +12 if the mixing step draws the weight map it used.

**6. Should-fix, +1 spec of about 12 lines: controls and labels.**
- **Controls.** Runs 1, 2 and 7 were made with older tail code and with coarse ages ending 12000 and a slice alias (`config_used.R:11-12`). The design says "same downstream settings" (`:264`) but not how. Check: the current tail reproduces run 2's saved `forcing_by_period.csv` from run 2's saved prediction summary. If it does not, rerun the controls. Scripts 7 and 7a measured 70 and 76 minutes (`docs/cc/2026-11-01_refit_runs_log.md:44-45`).
- **Labels.** The run's settings must say `model_id = "mod8"`, or its records will name `loc100_linear` (`config.R:84`) for model-8 predictions. `albedo$statistic` has no true value for a mixture, so the sources must be in the record.

**7. Should-fix, 0 code: the mixture's spread columns.**
- **What the draws are.** Residual scatter at fixed coefficients (`docs/cc/2026-11-29_methods_draft_from_code.md:230`; `docs/cc/questions_for_andria_scientific.md:74-104`).
- **Common seed.** As far as I know it does not pair two different fits, because R draws beta values by rejection. I did not re-read the package sources.
- **Consequence.** If the draws are in effect independent, the mixed sd is smallest at middle weights (hand check). Script 7's SD and CV maps (`scripts/7_plot_preds.R:195-206, 309-337`) would then show partly snow-covered cell-months as the most certain.
- **Scope.** Forcing is unaffected.
- **Design's finding 4.** I agree with its wording. Its reversed-order test misses this systematic shrinkage.
- **Check.** Compare the mixed sd with sqrt((1-w)² sd_free² + w² sd_snowy²) from the two summary files.

**8. Should-fix, about -15 lines: branches and join that guard nothing.**
- Both runs predict every cell in every month they ran, so "weight 0 with snowy missing" cannot occur outside July and August. Those two are settled by which months the snowy run has.
- Both script-6 records read the same predictor table (md5 76694b59..., line 10 of each). So `identical()` on the key columns, then position, is stricter and cheaper than a join on eight columns of 7.2 million rows.
- The "shuffled rows" test goes with it.

**9. Nits on records.**
- (a) "Equal-year averaging is an explicit project choice" (`:65`): it is Astra's adaptation "proposed for Chris's approval" (`docs/cc/2026-11-04_snow_mixing_design_codex_gpt6astra.md:71`). The plain-mean aggregation at decision `:23` is in the condensed review, not in Chris's text (`:1-14`).
- (b) "Simplest evidenced extension ... dated monthly climate-model snow-cover fractions" (`:160`): the stored passage shows Ghimire swapping CCSM4 for the MODIS climatology under "an assumption of stationarity" (`docs/cc/2026-10-29_refit_references_claims_check_part2.md:160`). Nothing stored shows time-varying snow weights.
- (c) The ERA5 lead (`:164`) is false. `data/era5/` in the main checkout holds only radiation files `era5_ssrd_fdir_*` (`tools/download_era5_radiation.R:6-17`). The handover's label at `:130` is wrong and should be corrected (one line).
- (d) Question 3 bundles every addition into one approval. Chris's rule asks for one question per proposal, with files and lines.
- (e) Questions 2, 5 and 6 repeat open entries (`docs/cc/questions_for_andria_scientific_from_2026-10-20.md:242-252, 369-373`; `docs/cc/questions_for_andria_scientific.md:314-316`). Update those rather than add.
- (f) The design never lists the files it touches by path.
- (g) The quote at `:151` is accurate but was said of the case studies, not of the weights.

**10. Nit: the download is not yet an approvable item.**
- No route (who, with which login, by what means), no checksum source, no saved granule list.
- The planning size on record is not cited: about 3.3 GB nominal for 118 files, with its unit caveat (`docs/cc/2026-11-04_snow_mixing_design_codex_gpt6astra.md:34, 40`).
- No trunk code has yet read an HDF4 file, though the driver is in the environment recipe (`README.md:326-331`). Read one file first.
- If the CSV is catalogued it must be committed and added at `tests/test_paths.R:25-28` (checked at `:54`).

## Checked and found correct

- **Script 2:** `:45-53, :170-172, :199-225`.
- **Albedo build:** `:36-41, :118-119, :512-516, :529-551` (the share is the equal-year mean of annual shares, as the design's formula says), `:858-862, :906-926, :941`.
- **Helpers and scripts:** `R/paths.R:49-52, 82-86`; `R/preparation.R:158-165`; `R/run_manifest.R:95-108, 160-194`; `R/random.R:8-15`; `R/differences.R:47-53, 142-158`; `R/forcing_breakdown.R:43-51`; `scripts/6_prediction_model.R:55, 72-79`; `scripts/7_plot_preds.R:118`; `scripts/7a_alb_diff_full.R:104-124`; `scripts/8_radiative.R:99-139`; `scripts/9_forcing_barplot.R:170-179`; `tools/verify_change.R:17-23, 115`; `config.R:69-85`.
- **Runs:** both `config_used.R:7-10` (mod8, full_75, 100 draws, seed 1549466984); the same predictor-table hash in both script-6 records.
- **Run files the design could not check.** The sample, summary and point files of both runs are on this machine: twelve months for run 2, ten for run 7. They are under `/home/expert/Documents/contracting/Andria/paleo-RF-verify/8e3f3a4/.rundirs/run2-snowfree-2/` and `.../74b5482/.rundirs/run7-snowy/`. Their script 7a and 8 tables and run 1's summary are there too. Hashes not checked.
- **Records:** decision `:4-8, :10-14, :23`; runs log `:215-217`; identity check `:25-28, :64-67`; claims check `:104-109, :158-163`; `archive/README.md:15-20, 26-31`; `archive/archive_2_monthly_GLOBALB.R:35, 39`.
- **Arithmetic:** 118 = 10 + 9 x 12; day tokens 061 (2000 is a leap year) and 335; every number in the hand check and in the design's findings 4 and 5.
- **Cell table header** (the design had not opened it): `full_75_share_snowy`, `any_75_share_snowy`, `land_pixels`, `_years`, `_coverage`, `_days` are present.
- **Branches:** `chris-dev` is 50649fb. `plans-1202` has moved on from 9f1a336 to dba0f08.

**Citations.** Barnes and Roy 2010 and Ghimire et al. 2014 are verified by the repository's own audit and full-text check. Unverified by that audit, and recorded only where shown:
- the MOD10CM dataset reference, its DOI and the file-name form (the two Astra designs);
- Lorenz et al. 2016 (`archive/README.md:26-28, 42`);
- Hopcroft et al. 2026 and the TraCE and iTRACE archive notes (`docs/cc/2026-10-15_snow_and_water_masking_codex_gpt6astra.md:128-130, 171`).

I add no citation of my own. For the temperature-shift scheme I found no precedent in the records.

## The mixing step: two shapes, neither needing the reader

- **A branch in script 6 chosen by settings** (two source run folders, one weight table). The existing summary lines serve both paths, so nothing is duplicated. The old path must then pass the seed-1 anchor again; script 6 measured 11 to 19 minutes.
- **A stand-alone tool** taking two run folders and a weight table, in the pattern of `tools/compare_cv_hindcasts.R:111-115`. No pipeline file changes. The tail then records the prediction summary as "stale (allowed)", as runs 1, 2 and 7 did for their copied fits, and the summary lines are either duplicated or moved into a shared function.

I lean to the script-6 branch if the mixture is to become the paper's method, and to the tool if it stays a trial on runs 2 and 7. That is question 1's consequence, and Chris's choice.

## What the proposed verification misses

1. **End points against the saved runs.** Weights all 0 must reproduce run 2's monthly summaries, and weights all 1 run 7's. Their MD5s are in the two script-6 records (January: 5fadb8fe... and 62a8fa49...). If the bytes differ for a harmless reason, require exact equality of values.
2. **Means.** Mixed `alb_mean` = (1 - w) x run 2's + w x run 7's, from the two summary files, to 1e-12.
3. **Tail linearity.** The mixture's script 7a and 8 rows against the saved tables of runs 2 and 7, equal to run 2's exactly in July and August and wherever the weight is 0.
4. **Control reproduction** (finding 6).
5. **The 19 October gap check.** Flag-share mixture against run 1, by month, as a measured number with no pass mark.
6. **Weight table.**
   - Values within 0 to 1.
   - Years at most 10, and at most 9 in January and February.
   - Missing values counted by month and band.
   - Highest in winter.
   - Agreement with `full_75_share_snowy` on common cells, reported.
7. **Spread** against the independent-draws formula (finding 7).
8. **Same cell-months** as the control (finding 1).

Passing anchors would show the old path only, as the design says.

## Architectural additions and line cost

Estimates on the design's basis, code plus tests; not measurements.

| Part | Design | My view | Named separately in the design? |
|---|---:|---:|---|
| Maps | 50, in script 2 | about 40, figure tool | Yes; the file-dependent behaviour in script 2 is not named as an option |
| Weights tool, CSV, two catalogue entries | 120 | 120, once the download is approved; none for a flag-share first run | Yes |
| Panel columns in a committed input | 35 | 0 now; about 10 disclosure | Yes, but bundled with the threshold, which is a new rule of its own |
| Mixing function and step | 115 - 20 | about 80 | Yes |
| Settings, schema, legacy and historical entries | 85 with the reader | about 30 | Bundled with the reader |
| Source reader (new check mechanism) | in the 85 | about 10 inline | No: bundled |
| Missing-weight and endpoint rules | 25 | about 3, or 0 with a fill rule | No: not named as new rules |
| Mixture captions in script 7 | not costed | 0 | No |
| Verification specs | 35 | about 45 | Yes |
| Raw-data folder and ignore line | 2 | 2 | Yes |
| **Code and tests** | **467 (447 net)** | **about 340** | |
| Documents | 345 | cannot check: not itemised by file, and includes the design report itself (`:268`) | |

**Files the design would touch, by my reading** (it gives no list):
- `scripts/2_calibration_lct_bluesky.R`, `scripts/6_prediction_model.R`, `scripts/7_plot_preds.R`
- `tools/prepare_bluesky_albedo.R`, `tools/check_cover_contrasts.R` (MD5 pins)
- `R/run_manifest.R`, `R/paths.R`, `R/config_schema.R`
- `config.R`, `configs/legacy_config.R`
- `data/albedo_modis_cells.csv`
- four test files
- new: `tools/prepare_snow_weights.R`, `R/snow_mixing.R`, the snow CSV and its provenance

**My version leaves untouched:** scripts 2 and 7, the albedo build, the committed cell table and `R/run_manifest.R`.

Recommendations here authorise nothing. Each addition is Chris's to approve.

## Questions for Chris or Andria

1. **Chris: which pair of runs?**
   - (a) Runs 2 and 7, model 8, as decided on 4 November. This is a method trial, comparable with runs 1, 2 and 7 only.
   - (b) Wait for snow-free and snowy fits of `loc100_linear`. None exist; today's full run is all-days (`/home/expert/Documents/contracting/Andria/paleo-RF-wt/questions/docs/cc/verification/2026-12-02_full-run-dalton.R:1-7`).
   - (c) Both, (a) first.
   - Meanwhile: no mixture; the trunk predicts with one all-days calibration.
2. **Chris: is the snow-shift test of 19 October part of this work, later, or dropped?**
   - If now, its sizes still need the literature check you asked for.
   - On record is only an example (±0.1 and 0.2, earlier or later melt).
   - A data-based option, with no precedent checked, is the snowiest and least snowy year of 2000 to 2009 from MOD10CM itself.
   - Meanwhile: snow is today's at every slice.
3. **Chris: "compared beside it" (29 October).** Maps of the two shares only, or also a second mixture with the flag share? The second gives the gap check against run 1 and needs no download. Meanwhile: neither.
4. **Chris: where the snow product has no value (polar night).**
   - A missing mixture: months drop from those cells' annual means.
   - The snowy prediction, in the spirit of your 19 October rule.
   - Decide after the count.
   - Meanwhile: every run has twelve months in every cell.
5. **Chris, then Andria: minimum support.**
   - Disclose only, with no refit. This is all a mixture of saved runs allows.
   - Or leave thin panels out of the calibrations, or down-weight them. That means refitting both.
   - Andria already has this as "a minimum share or weights" (`docs/cc/questions_for_andria_scientific_from_2026-10-20.md:248-252`).
   - Meanwhile: every non-missing panel value enters the fits with equal weight.
6. **Chris: does "no snow-free days, share 1" still hold when the share comes from MOD10CM?** Meanwhile: nothing applies it.
7. **Chris: where the mixing lives** (the two shapes above). Meanwhile: neither exists.
8. **Andria: fixed modern snow as the paper's claim.** Already open (same file `:369-373`); update that entry.

## Not worth doing

- The source reader as a mechanism.
- Panel-support columns and any threshold before a refit is decided.
- Maps inside script 2, and mixture captions in script 7.
- Endpoint branches, the key join, and the shuffled-rows test.
- Re-testing the unchanged tail.
- A second valid-sub-cell column.
- I agree with the design on: no past-snow atlas, no temperature regression now, no GlobAlbedo workflow, no water-balance revival, no scenario machinery (a scenario is just another weight table).
- Of my own: I do not propose using the linearity as a production shortcut now, only as a check.

## Not checked

- No R was run.
- No MD5 was computed.
- No RDS or HDF content was read.
- No MOD10CM file exists here, so its codes, gaps and sizes are unseen.
- Monthly albedo files were spot-checked, 36 of 4,484.
- The package sources for the draws were not re-read.
- No web search was made.
- Whether this machine is the laptop or the workstation is unknown; the run folders and `data/modis_albedo/` are present here.
- I have not seen Astra's parallel review. Anything we agree on that neither has run is unchecked.

**Key files, absolute:**
- `/home/expert/Documents/contracting/Andria/paleo-RF-wt/plans/docs/cc/2026-12-02_snow_plans_design_codex_gpt6astra.md`
- `/home/expert/Documents/contracting/Andria/paleo-RF-wt/plans/docs/cc/questions_for_andria_scientific.md`
- `/home/expert/Documents/contracting/Andria/paleo-RF-wt/plans/docs/cc/2026-10-29_refit_plan_decisions.md`
- `/home/expert/Documents/contracting/Andria/paleo-RF-wt/plans/scripts/6_prediction_model.R`
- `/home/expert/Documents/contracting/Andria/paleo-RF-wt/plans/scripts/9_forcing_barplot.R`
- `/home/expert/Documents/contracting/Andria/paleo-RF-wt/plans/R/differences.R`
- `/home/expert/Documents/contracting/Andria/paleo-RF-wt/plans/R/run_manifest.R`
- `/home/expert/Documents/contracting/Andria/paleo-RF-wt/plans/tools/prepare_bluesky_albedo.R`
- `/home/expert/Documents/contracting/Andria/paleo-RF-wt/plans/tools/compare_cv_hindcasts.R`
- `/home/expert/Documents/contracting/Andria/paleo-RF-verify/8e3f3a4/.rundirs/run2-snowfree-2/`
- `/home/expert/Documents/contracting/Andria/paleo-RF-verify/74b5482/.rundirs/run7-snowy/`

Files read: about 66, whole or in part. Tool calls: 117 before this hand-back.
