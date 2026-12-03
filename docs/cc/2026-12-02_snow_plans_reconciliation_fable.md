# Reconciliation reply to Astra's revised snow plan (Fable, 2 December 2026)

Repository paths are relative to `/home/expert/Documents/contracting/Andria/paleo-RF-wt/plans/`. "Revised plan" is `docs/cc/2026-12-02_snow_plans_reconciliation_codex_gpt6astra.md`. Read only; nothing was run.

**Verdict.** The revised plan can go to Chris. Three reductions remain, and one new problem: the retrieval share has no value for about half the cells in December, so it cannot simply be run through the forcing scripts.

## 1. Astra's points I agree with (each re-checked)

- **The spread formula is not a pass mark.** The exact identity has a covariance term. I re-derived 0.028284 (no covariance) and 0.04 (fully correlated). Report the no-covariance value as a comparison only.
- **Drop my approximate panel-day count.** Astra's counter-example is right against `tools/prepare_bluesky_albedo.R:538-549, 914-926`: days (1, 9) and shares (1, 0) give 2.5 against a true 0.5. The error is unbounded exactly for thin panels. I withdraw it.
- **Missing weights can move a mean either way.** My +20% holds only where the dropped months are zero. Compare the actual cell-month sets per kernel. `check_common_availability()` already does this strictly (`R/hindcast_comparison.R:69-72`).
- **Linearity has conditions.** Fixed weights; the same ice treatment, kernels, rows, settings and tail code; rows only, never aggregated totals.
- **My "about ten lines" for the source checks was low.** Astra's 8 + 16 + 4 code lines are credible.
- **The file holding the 19 October decision is frozen** (`docs/cc/questions_for_andria_scientific.md:3-5`). I wrongly listed it as a place to update. Updates go in the file from 20 October. `AGENTS.md` still names the frozen file as living; that is a one-line fix for the main session.
- **The twelve acceptances** restate my findings correctly. I spot-checked their cited lines.

## 2. Still disputed

**D1. Should-fix: the retrieval-share export and its second committed table (revised plan `:99-108`).**
- **Evidence.** The share is already read by exact cell centre in one existing line, `tools/explore_cover_contrasts.R:92`, through `column_by_month()` (`R/preparation.R:145-156`). The cell table is already a catalogued input (`R/paths.R:51`).
- **Consequence.** One committed column would be copied into a second committed file, with its own provenance, catalogue row and test to keep in step.
- **Fix.** Read the column `<version>_share_snowy`, taking the version from the source runs' settings. About -18 lines of code and tests, -14 of catalogue and provenance, and two fewer committed files.
- **What settles it.** Chris's choice (question 4).

**D2. Should-fix: the third setting as a free path, read "locally" (revised plan `:120, :136`), while the files are also catalogued (`:108`).**
- **Evidence.** A catalogued input needs no local reader: `read_input()` hashes and records it (`R/run_manifest.R:15-16, 95-108`). The project already picks among catalogued inputs with one setting whose values are catalogue ids: `config.R:124-132`, `R/config_schema.R:28-29, 178`, `scripts/7a_alb_diff_full.R:48`, `tests/test_paths.R:67-69`.
- **Fix.** The setting names a weights source by id. A later shifted table is then one catalogue row and one legal value. The local read-and-record lines go.
- **What settles it.** Chris's choice (question 6).

**D3. Blocker for one recommended run: "a separate retrieval-share mixture as well" through scripts 7 to 10 (revised plan `:154`).**
- **Evidence.**
  - The share exists only where the all-days albedo does (`tests/test_preparation_albedo.R:104-110`).
  - Run 1 could fit 1,416 of 2,808 cells in December, 1,726 in January, 1,866 in November and 2,397 in February (`docs/cc/2026-11-01_refit_runs_log.md:30-31`).
  - The northernmost December value is at 53.5 N (`docs/cc/questions_for_andria_scientific_from_2026-10-20.md:183-184`).
- **Consequence.** About half the cells have no weight in December, at latitudes where the sun is up and the kernels are not zero. Neither conditional rule covers this: it is not a night gap, and there are no retrievals at all. Annual means from such a run cannot be set beside run 1's.
- **My own error.** My first review proposed this run without the caveat.
- **Fix.** Make the 19 October gap check at the prediction level: mixed `alb_mean` against run 1's, by month, on the cell-months that have a share. No tail run is needed (scripts 7 and 7a measured 70 and 76 minutes).
- **What settles it.** One count of missing `full_75_share_snowy` by month in the cell table, then Chris's choice (question 2).

**D4. Should-fix: weight validation as its own 16-line addition (Astra's question 8).**
- **Evidence.** `column_by_month()` already stops on a missing column and matches exact centres (`R/preparation.R:145-156`). The risk that is real is a percentage not divided by 100 (revised plan `:110`).
- **Fix.** One line in the mixing function that stops on a weight outside 0 to 1. About -13 lines, and no separate question.

**D5. Records: Chris's questions written into Andria's file (revised plan `:259-262`).**
- **Evidence.** The file is "Open questions for Andria" and each entry says "what we need from you" (`docs/cc/questions_for_andria_scientific_from_2026-10-20.md:1, 11-12`). The first question of its section 8 asks Andria about the basis for choosing the model (`:358-360`), not which saved runs to mix.
- **Fix.** Ask Chris directly. Record his answers in the decision record, and beside Andria's entries only where she must review. No line effect.

## 3. New in the revised plan: what I checked

**Confirmed.**
- The table's arithmetic: 317 + 161 + 180 - 18 = 640. The document list sums to +180 and -18.
- The new hand check: cell B goes 0.50 to 0.40; the surface weights (0.20, 0.60, 0.20) and (0.40, 0.45, 0.15) each sum to one.
- The map tool fits the existing pattern (`tools/plotting/plot_training_support.R:32-37, 96-97, 115-116`). "Do not choose behaviour from whether a file happens to exist" is right.
- No change to `R/run_manifest.R`.
- Nullable settings have a precedent (`config.R:109`; `R/config_schema.R:131-135`). By my reading `fill_missing_settings()` handles a NULL default (`R/config.R:45-64`). Only a text default exists today (`R/config_schema.R:207-209`), so the tests must cover a saved configuration without the new group.
- The source records give paths relative to the source run's own folder (`results/run7-snowy/config_used.R:25`), and `root_relative()` matches them (`R/paths.R:184-191`). The tracked copies under `results/` are the safer side of a hash comparison (`docs/cc/2026-11-01_refit_runs_log.md:234-236`).
- The acquisition table matches the 4 November record (`docs/cc/2026-11-04_snow_mixing_design_codex_gpt6astra.md:34-44`).
- Section 6 is honest: the first delivery does not complete the snow plan.

**Rejected or incomplete.**
- **"All absent retains ordinary prediction" (`:120`).** Every key must be present (`R/config.R:30-33`). It must read "all NULL".
- **The read before the loop.** The branch must also cover the read of the past cover table (`scripts/6_prediction_model.R:34-36`). In a mixture run with stale inputs not allowed, that line stops the script, because no script 1 record exists in the run folder (`R/run_manifest.R:168-169, 189-191`).
- **The night-gap rule cannot be applied from the table as specified.** "Invalid codes remain missing" (`:110`), and the listed columns keep no reason. If question 11 may choose that rule, the table needs one column marking night. About +3 lines; decide before the tool is written.
- **The share-1 rule is already true of the retrieval share.** A cell-month whose retrievals are all snowy has share 1. The rule can only change MOD10CM weights.
- **The disclosure can count cells, not area.** Script 6 has no cell areas; they are made in `scripts/7a_alb_diff_full.R:106-111`.
- **End-point checks.** Run the mixing function on one month of the real files. Two more runs of script 6 are not needed (11 to 19 minutes measured each).

**Order.** The retrieval-share maps, and the mixing with its end-point and control checks, can be built and verified before any download.

## 4. Additions and line costs, item by item

Astra's figures are net lines of code, tests and documents. Mine are estimates on the same basis.

| Addition | Astra | My view | Net I expect |
|---|---:|---|---:|
| Map tool | 66 | Agree. My 40 was low. | 66 |
| Weights argument for the maps | 8 | Agree; it becomes a source id. | 8 |
| Retrieval-share export | 18 | Remove (D1). | 0 |
| MOD10CM reading and aggregation | 132 | Agree, once the download is approved; plus a night column if needed. | 132 to 135 |
| Prepared tables and catalogue rows | 28 | One pair, not two (D1). | about 14 |
| Raw-data folder and ignore line | 11 | Agree. | 11 |
| Mixing function and script 6 branch | 116 | Agree in kind. 70 code lines is high for one line of arithmetic. It must cover line 34. | 100 to 116 |
| Three settings with schema and defaults | 48 | Agree in number. The third is an id. "NULL", not "absent". | 48 |
| Source-settings comparison | 17 | Agree. It stops run 7 being mixed with runs 4 or 6. | 17 |
| Source-file hashes and recording | 28 | Keep the recording. The comparison can sit in the verification spec for a fixed pair. | 15 to 28 |
| Row identity | 9 | Agree. Mixing by position is unsafe without it. | 9 |
| Weight validation | 16 | One line (D4). | about 3 |
| Panel presence and weight exposure | 16 | Agree; counts of cells. | 16 |
| Verification specs and reports | 85 | Agree. | 85 |
| Record corrections | 42 | Agree; documents only. | 42 |
| **Total** | **640** | | **about 570 to 600** |

On the hash check: the risk is real here. These runs were cut by a power failure and a forced restart (`docs/cc/2026-11-01_refit_runs_log.md:87-98, 138-145`).

Two things Chris should see plainly:
- **Code and tests are not smaller than in the first design:** 478 now against 467. What fell is documents (345 to 180) and reach. Scripts 2 and 7, the albedo build, the committed cell table and the manifest core are no longer touched. Script 6 is the only pipeline script edited.
- **The two conditional rules** (15 and 17 lines) are rightly left out of the total.

Nothing here authorises an addition.

## 5. Final questions, one per proposal

"Both" means Astra and I agree it must be asked. Questions 1 to 13 are for Chris directly. Only 14 to 16 touch Andria's file.

1. **Maps (both).** Approve `tools/plotting/plot_snow_weights.R` (about 74 lines), or keep only the existing calibration maps? Meanwhile: no snow map exists.
2. **"Compared beside it" (both; the middle option is mine).**
   - Maps of the two shares only.
   - Also the gap against run 1 at the prediction level, on cell-months that have a share.
   - Also a full retrieval-share run through scripts 7 to 10. This first needs a rule for the cells with no share, about half of them in December.
   - Meanwhile: no comparison exists.
3. **MOD10CM recipe (both).** Plain mean of valid land sub-cells per cell, year and month, then an equal mean over years; or another stated recipe? Meanwhile: no code reads MOD10CM.
4. **Weight tables (both ask; we differ).**
   - Commit and catalogue the MOD10CM table only, and read the retrieval share from the cell table (mine).
   - Commit and catalogue both (Astra's).
   - Keep them outside the catalogue.
   - Meanwhile: no weight table exists.
5. **Where the mixing lives (both).** A branch in script 6 with one function in `R/`, including the row check and one range line; or a stand-alone tool? Meanwhile: no mixing code.
6. **Settings (both ask; we differ on the third).**
   - Two run folders plus a weights source chosen by id (mine).
   - Two run folders plus a weights file path (Astra's).
   - A fixed one-off with no settings.
   - Meanwhile: none.
7. **Source-settings check (both).** Stop unless the two source runs' settings agree apart from the albedo statistic and months? Meanwhile: nothing prevents mixing run 7 with run 4 or 6.
8. **Source-file hashes (both; the placement options are mine).**
   - Compare in script 6 (about 28 lines).
   - Compare once in the verification spec against the tracked records (about 15 with the recording).
   - Record only.
   - Meanwhile: nothing checks them.
9. **Download (both).** Approve the 118 MOD10CM files, fetched by you through Earthdata Search into `data/mod10cm/061/`, once the granule list, sizes and checksums are supplied; or defer? Meanwhile: no MOD10CM data.
10. **Which runs (both).** Runs 2 and 7 (model 8) as a labelled trial; wait for snow-free and snowy fits of `loc100_linear`; or both? Meanwhile: the trunk predicts with one all-days calibration.
11. **Missing weights, after the count (both).**
    - A missing mixture: months drop out.
    - The snowy prediction where the product marks night.
    - Another stated rule.
    - Hold the affected results.
    - Meanwhile: every existing run has twelve months in every cell.
12. **"No snow-free days, share 1" (both).** Keep it when MOD10CM gives the fraction, or let MOD10CM decide? Meanwhile: nothing applies it.
13. **Snow-shift test (both).** In this work, later, or dropped? If kept, the sizes still need the precedent check you asked for. Meanwhile: weights are fixed across slices.
14. **Support (both): Chris, then Andria.** Disclose only (about 16 lines in script 6's record), or exclude or down-weight thin panels and refit both calibrations? Update Andria's entry at `docs/cc/questions_for_andria_scientific_from_2026-10-20.md:248-252`. Meanwhile: every non-missing panel value enters the fits with equal weight.
15. **The claim (both): Andria.** Vegetation effect under fixed modern snow, or is changing past snow required? Update the entry at `:369-373`. Meanwhile: the code reconstructs no past snow.
16. **Canopy (both): Andria.** Accept the shared MODIS limit as a caveat, restrict the reading, or require ground-snow evidence? Update the entry at `:242-247`. Meanwhile: both calibrations carry the limit.

Astra's separate question on weight validation I would not ask (D4).

## 6. Agreed but checked by neither of us

- MOD10CM's gaps and codes.
- The covariance of the paired draws.
- That today's tail reproduces run 2.
- Any file hash.
- The HDF4 read.
- NULL defaults in practice.
- The count of missing shares on the prediction grid. My December figure comes from run 1's calibration rows.

Agreement on these is not evidence.

This round: 4 files read and 5 tool calls. The rest rests on the first round's reading (about 66 files, 117 calls).
