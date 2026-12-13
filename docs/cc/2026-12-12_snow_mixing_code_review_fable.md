# Snow mixing: Fable's code review (12 December 2026)

Fable (`science-reviewer`), read only, of commits 253cc5e and 3434340. Verbatim.

**Verdict.** Fix before verifying. Mixing arithmetic, the moved aggregation, script 6's ordinary path and old saved configurations hold by reading; four cells inside the forcing domain end with July and August only, and some additions were not approved. Paths are relative to `/home/expert/Documents/contracting/Andria/paleo-RF-wt/snow-mix/`.

**Hand check.** Weights .25, .5, missing with night, missing: (.2, .3) with (.7, .5) gives .325, .350; (.3, .2) with (.7, .6) gives .50, .40; the third takes snowy; the fourth goes at both ages. Code agrees (`R/snow_mixing.R:51-54`). Table: 1,363 missing (384, 31, 204, 744); 1,337 night, 26 not: Sol's counts hold. Nine rows fit the recipe (ten Julys: the duplicate granule is out).

**Deletions first**
1. Chris's rule, his call. Every missing value is November to February north of 60° N. The night flag only sets apart the 26: all November at 78.5° N, dark too, outside the forcing domain. It is TRUE for 181 cells in July and 121 in September, mostly coastal, down to 18.5° N (`data/snow_mod10cm_cells.csv:17299`), so code 211 is not only polar night. "Missing means weight 1" gives the same forcing: −4 lines (`R/snow_mixing.R:11-12,16,23`), one column.
2. `scripts/6_prediction_model.R:111,115`: restore `rep(month)`; the edit guards a month with no rows, and line 111's table is in no anchor the legacy spec compares. 0 net.
3. `R/paths.R:54`: catalogue row for the provenance note; nothing reads it. −1, with its name in `tests/test_paths.R:27`.

**Defects**
1. Should-fix: `tools/prepare_snow_weights.R:5`, `R/snow_mixing.R:35`. The table has the albedo table's 2,866 cells; the hindcast has 2,870. (−132.5, 69.5), (−114.5, 61.5), (−112.5, 62.5) and (−112.5, 63.5) have no row (`data/elev_land_mean_cells.csv:271,790,873,951` has them), so ten months are dropped and July and August kept; `scripts/9_forcing_barplot.R:175` takes those two as annual forcing. Not in Sol's 26; the spec passes anyway (`docs/cc/verification/2026-12-12_snow-mixing.R:37-39`). Fix: centres from that elevation table (the neighbours have values), 0 lines, +48 rows. Under the retrieval share they stay summer-only: a question for Chris.
2. Should-fix: `tools/compare_hemlock_snow.R:60,62` hard-code `fill_missing = TRUE`; the other tools stop unless given `--fill-missing` (`tools/compare_cv_hindcasts.R:88,101`, `README.md:141`). +1 line, +1 spec argument.
3. Verification: no comparison of `forcing_by_period.csv` with the baseline (brief, item 3), no MOD10CM coverage printed (+4 spec lines); the retrieval branch (`scripts/6_prediction_model.R:33-35`) never runs; neither spec has run (`commit = 'COMMIT'`).
4. Records: the methods draft (`docs/cc/2026-11-29_methods_draft_from_code.md:99`) still says no mixing code exists; the agreed note on the mixed spread is missing.

**Unapproved additions** (besides defect 2)
- `tools/compare_hemlock_snow.R:128,137`: guards for a month without common cells; neither weight source gives one. −1.
- `vctrs::vec_match` (`R/snow_mixing.R:51`): a new direct package; elsewhere `match(paste(x, y))` (`R/preparation.R:153`). 0 net.

**Line cost.** About +243 net by file lengths, against +213 approved for these files; the excess is the spec and the test.

**Not worth doing.** Requiring both run folders; testing draws between the end points.

**Limits.** No R run; no RDS or HDF opened. Cell sets from `docs/cc/2026-10-29_refit_plan_codex_gpt6astra.md:65-71` and the CSVs. Scripts 7 to 10 on absent cell-months by reading only (`scripts/7a_alb_diff_full.R:183,195`).

About 50 files read; about 120 tool calls.
