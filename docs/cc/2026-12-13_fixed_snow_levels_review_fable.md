**Verdict.** Build only the approved all-snowy endpoint. Hold snowier April: every other level is arithmetic on finished runs.

**Benefit.** One table of forcing against assumed snow, none to all.

**Hand check.** Astra's numbers and midpoint claim are right (−0.532, +0.812, +2.156; `R/differences.R:143`, `scripts/8_radiative.R:111`) but test linearity, not the April lines. Hemlock decline, northeast, HadGEM3 vegetation forcing, 12-month mean (`paleo-RF-verify/c0c8f13/.rundirs/snow-mixing/hemlock/hemlock_by_month_and_run.csv`): snow-free −1.306, modern −1.203, all-snowy −1.184 W/m². Snowier April: about −1.25 (regional-mean estimate).

**Deletions first**

1. **Hold `snowier_april`: −100 lines, one run, one spec.** With weights fixed over age, each row of script 8's table is (1−w) × the snow-free run's row + w × the snowy run's row, for any weights, vegetation and ice parts alike (`R/snow_mixing.R:52`; `R/differences.R:143-158,169-174`; vegetation part checked to 1e-9 on the northeast, 12 December). Four changed lines in that day's read-only script (`docs/cc/2026-12-12_hemlock_snow_mix_gap_by_month.md:78-117`) give the April level there exactly; expected effect −0.05.

2. **Uniform levels need no code.** Totals (scripts 9, 10) blend exactly when one coefficient covers every cell and month and both runs share rows and gaps (`scripts/9_forcing_barplot.R:173-178`): w + k(1−w) is (1−k) × modern + k × all-snowy; (1−k)w is (1−k) × modern + k × snow-free; any k. Means only, never SDs or quantiles (`scripts/7a_alb_diff_full.R:36,124`). Support: equal `area_m2` in all four runs; mixed July and August rows identical to the snow-free run's.

**Findings**

3. **Should-fix, +0.** `weights$value = 1` keeps 26 November cell-months at 78.5°N that modern drops (`data/snow_mod10cm_cells.csv:11867`). Outside 27 to 74°N: forcing unaffected, rows differ. Use `weights$value[!is.na(weights$value)] = 1`.

4. **Should-fix, no code: precedent.** Brown and Robinson (abstract, from memory): North American April snow extent fell significantly over 1970 to 2010, March did not; hemispheric April extent fell about 11%. That supports "April responds to warming", not a Holocene level, nor tripling the northeast April fraction (0.22 to 0.68, a month's delay in melt). MOD10CM: today's fractions only. The repository's own record leaves even the direction open (`docs/cc/2026-10-15_snow_and_water_masking_codex_gpt6astra.md:83`).

5. **Should-fix, no code: disclosure.** Add October (6 of 83) and November (42) (`docs/cc/2026-11-01_refit_runs_log.md:226-227`). All-snowy minus modern in the northeast: +0.02 annual; by month October −2.10, June +1.27, September +1.00, April −1.02, November +0.90. Months without snowy cells decide it. Uniform levels add snow where there is none today, so they inherit this in proportion to k.

6. **Should-fix, no code.** The design reads levels through the vegetation part, but they move the ice part more: newly exposed land takes the level's albedo (`R/differences.R:145`). 8 to 10 ka, global-equivalent: ice part 0.259 snow-free, 0.185 modern; headline 0.260, 0.191, 0.146 all-snowy (script 10's rows). Endpoints do not bracket: 4 to 6 ka 0.0090, 0.0063, 0.0124.

7. **Verification, about +8 in the endpoint's spec.** Assert all-snowy forcing rows equal the snowy run's (ten months) and the snow-free run's (July, August), and modern rows equal (1−w) × snow-free + w × all-snowy in every forcing column; print the level table there, with total and ice part. Astra's sums are right: total about +107/−4 with these, nothing beyond the approved addition.

**Questions**
- Chris: uniform levels by blending, or also a shaped level (April only, or each month taking its colder neighbour's fraction; about +100 with records)? Meanwhile nothing changes.
- Chris or Andria: what size is "snowier"? Nothing checked sets one.
- Chris: quote all-snowy for the year, or only months with local snowy cells?

**Not worth doing.** A blend tool or setting; guarding `pmax` (March and April have no gaps).

**Limits.** No R; binary tables unread: the row identity rests on code, the 12 December check and sampled CSV rows. No literature search.

Files read: 42; tool calls: 78.

*(Fable, science-reviewer role, 13 December 2026; saved verbatim by the main session.)*
