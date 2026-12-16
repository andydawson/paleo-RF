*(Science-reviewer role run on Opus 5.5 because the Fable limit was reached; Chris chose this on 16 December 2026.
Reviewed commit 266c968, before the wording corrections in c7baf72. Saved verbatim by the main session.)*

**Verdict.** No blocker. The code does what Chris chose. The documents leave out two things readers need to know, and the 16 December decision is not in the decision record.

**Benefit.** One more run (the fully snowy endpoint) gives the paper the forcing under no snow, today's snow and full snow, and any blend between them is exact arithmetic on finished runs, with no more code.

**Hand check.** One cell in January, today's snow weight w 0.25. Albedo from 6 to 4.5 ka: snow-free 0.20→0.22, snowy 0.60→0.55. HadGEM3 kernel −1.5 W/m² per 1% albedo.
- Forcing: snow-free −3.0; fully snowy +7.5 (its albedo is 0×0.20 + 1×0.60, exactly the snowy value); modern −0.375, which equals 0.75×(−3.0) + 0.25×7.5.
- Ice part (ice fraction 0.5→0.25, glacier albedo 0.68) blends the same way. A level half-way from modern to fully snowy gives +3.5625.
- The code agrees: `scripts/6_prediction_model.R:33`, `R/snow_mixing.R:35,40,52`, `R/differences.R:143-149`, `scripts/8_radiative.R:105-139`.
- Night-filled cell-months get weight 1. The other 26 missing cell-months (November, 78.5°N, `data/snow_mod10cm_cells.csv:11867-29903`) are dropped, and lie outside script 8's 27-74°N window.
- 'none', 'mod10cm' and 'retrieval_share' are unchanged. No random numbers are drawn. The run record holds the setting, the weights file's MD5 and 44 source files.

**Deletions.** `tests/test_config.R:188` only repeats the general refusal test already done at lines 164 and 167: −1.

**Findings.**
1. Should-fix, net 0. `docs/cc/2026-11-29_methods_draft_from_code.md:101` and `docs/cc/changelog_single_config_migration.md:2317-2318` say the extrapolation is limited to some northeast months. But the level sets weight 1 over the whole domain. Between 27 and 35°N, none of 247 cells has a snowy albedo in June or September, and 48 do in January (`data/albedo_modis_cells.csv`). So the run's totals, and every blend in proportion to k, rest on extrapolated snowy predictions there. I recounted the northeast numbers and they are right: of 83 cells, May 7, October 6, November 42, June and September 0. November (42 of 83) does not belong in the extrapolation sentence.
2. Should-fix, +1. Say that the level moves the ice part more than the vegetation part, because land newly exposed from ice takes the level's albedo (`R/differences.R:145`). For 8-10 ka, HadGEM3, global-equivalent, going from snow-free to modern: ice part 0.259→0.185, vegetation part 0.0009→0.0051 (`forcing_by_period_variant_sensitivity.csv:28,35` in both runs).
3. Should-fix, +1. `docs/cc/2026-12-12_past_snow_scenarios_brief.md:61` still says "weight 1 in every cell-month". Add the 16 December choice there, in Chris's words.
4. Nit, 0. The methods draft (`:99`) cites lines 26-36 and 53-56 of script 6; they are now 26-37 and 54-57.

**Minimal verification.** Run scripts 6, 7, 7a, 8, 9 and 10. Script 7 is needed because script 9 reads its coarse differences (`scripts/9_forcing_barplot.R:365`). Check:
- (a) The prediction rows are the same set as the c0c8f13 mixed run's, and their values are identical to the snowy run's (ten months) and the snow-free run's (July and August).
- (b) The same identity in every `rf_` forcing column.
- (c) Modern = (1−w)×snow-free + w×fully snowy, within 1e-9, with the same missing values. This holds on every forcing row in all twelve months (in July and August it reduces to modern = snow-free), because every cell-month inside the domain has a weight.
- (d) The legacy anchors. These prove only that 'none' is unchanged.

The uncommitted draft `docs/cc/verification/2026-12-16_all-snowy.R` already does (b) to (d). It checks (a) only by counting rows (lines 28-30); replace those lines with one `setequal` against the c0c8f13 run's prediction rows (−2).

**Not worth doing.** Re-running 'mod10cm' or 'retrieval_share'. A unit test of script 6 line 33, which would mean moving it into `R/`.

**Question for Andria.** Is snow in June and September across the south a meaningful endpoint, or should the blends be quoted only where there is snow today? Meanwhile nothing changes.

**Not checked.** I ran no R and did not read the binary tables. I compared scripts 7a and 8 at 85057e2 with the current versions by line count only.

Files read 40, tool calls 86.
