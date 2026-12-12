# Snow mixing: Fable's adversarial review of Astra's refreshed design (12 December 2026)

Fable (`science-reviewer`), read only, of `2026-12-12_snow_mixing_design_codex_gpt6astra.md`. Verbatim.

**Verdict.** Build after two changes: the MOD10CM weights as designed cannot be verified or rerun from the repository, and the retrieval gap is understated. The arithmetic and the benefit (a stated mix, measured against the baseline) hold. About 185 of 392 lines can go.

**Hand check.** Astra's numbers hold: A 0.325→0.350, B 0.50→0.40, forcing −5 and +20 W m⁻² (`scripts/8_radiative.R:105`). The mean of mixed draws equals the mix of means; points mix alike.

**Deletions first**
- One `R/` file, not two.
- `snow_weights` as the switch ("none", "mod10cm", "retrieval_share"): no both-or-neither rule, no "mod10cm" recorded for legacy and old runs (`R/config_schema.R:204-209`).

**Findings**
1. **Blocker: script 6 reads 115 raw MOD10CM files.** `read_input()` stops on uncatalogued files (`R/paths.R:195-201`), so nothing hashes them. `tools/verify_change.R` links only the frozen inventory (`:96-105`), copies only into the run folder (`:142-147`) and needs a clean worktree (`:252`); `.gitignore` lacks `data/mod10cm/`. Andria could not rerun it from a clone. Other external data are committed, catalogued files (`tests/test_paths.R:20-28`). Fix: build the table once and commit it: +15 lines, about 34,400 data rows.
2. **Should-fix: retrieval gaps.** `full_75_share_snowy` is missing (my count of `data/albedo_modis_cells.csv`) in December for 1,438 of 2,866 cells, January 1,126, November 977, February 435. Astra's alternative, the night mask, fills roughly 1,400 (my sun-angle estimate); 620 December cells at 54-63° N stay out. Affected cells' annual means would rest on as few as 7 months (`scripts/9_forcing_barplot.R:175`): not comparable with the baseline (question 2).
3. **Should-fix, wording: the draws are not paired.** Same seed, but they are residual scatter at fixed coefficients (`docs/cc/2026-11-29_methods_draft_from_code.md:215`) from a rejection sampler, so the streams separate at once (`rbeta`, from memory). Mixing saved draws equals re-simulating. Forcing is unaffected (`scripts/7a_alb_diff_full.R:124`); the mixed sd is smallest at middle weights (0.04 and 0.04 give 0.028 at weight 0.5), flattering script 7's SD maps. +2 document lines.
4. **Rows are identical**: both records show input MD5 76694b59… and 100 draws. A mismatch would mix wrong cells silently: one `identical()` stop, +4.
5. **Night rule** matches Chris's words. Recoding 211 as 100 before the mean is one line, not five, but alters part-night cells and the merged map: keep Astra's.
6. **Scripts 7-10** read only the prediction summary (`scripts/7_plot_preds.R:118`, `scripts/7a_alb_diff_full.R:36`), nothing from fits: unchanged. Tools that read fits cannot take a mixed run; the hemlock tool names runs by `albedo$statistic` (`tools/compare_hemlock_snow.R:62`), so an unnamed mixed run passes as all_days and the baseline is read twice.

**Verification misses.** Mixed `alb_mean` against (1 − w)·free + w·snowy joined by cell, slice and month; the retrieval branch on real data; tail code since 50649fb.

|Addition, with tests (estimates)|Astra|Mine|
|---|---:|---:|
|Settings|33|19|
|Script 6 branch, mixing function, source reads|122/−15|76/−15|
|Shared MOD10CM reader|47/−21|37/−21|
|Night rule|19|9|
|Row-identity stop|10|4|
|Hemlock tool: mixed run|40/−12|16/−6|
|Committed weights table|0|15|
|Specs (legacy stays), records (Astra: plus design, reports)|173/−4|78/−4|
|**Total**|**+392**|**+208**|

**Questions for Chris.** (1) Weights as a committed table, or raw files read in every run? (2) Retrieval gaps (4,144 of 34,392 cell-months): drop and compare on common cell-months only; use MOD10CM there (two definitions in one map); or weight 1 (wrong on snow-free winter coasts)? Meanwhile nothing mixes.

**Not worth doing.** In-code checks of source settings and hashes (once, in the spec); a nullable `snow_mix` group (the schema refuses one, `R/config.R:20-26`); re-simulating.

**Not checked.** No R run; no RDS or HDF opened; code 211, the night line and `rbeta` from memory; missing MOD10CM weights uncounted.

Files read: about 55; tool calls: about 120. Paths are relative to `/home/expert/Documents/contracting/Andria/paleo-RF-wt/snow-mix/`.
