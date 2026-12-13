**Verdict.** Not ready: the two share columns are not the split described, and one sentence gives the result's sign backwards. The main message survives on the Gap and weight columns alone.

**Found right.** The algebra; July/August handling; common cells (the same 83 throughout); no missing or night-coded weight in the box; run values, gaps, 12-month means, model terms and the July-to-October bullet against the tool's CSV; March and November mean weights (0.684, 0.167) recomputed from the weights file.

**Findings** (lines of `docs/cc/2026-12-12_hemlock_snow_mix_gap_by_month.md`, first version)

1. **Blocker, lines 98–102 (table 16–28).** `summarise()` works in order: by lines 101–102, `all_days`, `snowy` and `snow_free` are already the regional means (line 100's `gap` relies on this). So the share columns are products of regional means, not a per-cell split. Evidence: a per-cell split adds to the gap; these do not (March 0.93 + 2.70 = 3.63 against 3.60; April −1.25 against −1.22; November −1.05 against −1.09; December −0.71 against −0.75). March by hand: 0.316 × (−0.503 + 3.440) = 0.93; 0.684 × (0.507 + 3.440) = 2.70. Consequence: "splits exactly", −0.35, −0.01 and every November-to-April share are unverified. Fix, 0 net lines: put the two share expressions before `all_days =` (line 99), rerun, replace the columns and the sentences quoting them; they must then add to the Gap. Alternative, removing lines, no rerun: drop both columns; by month, May to October (mean weight at most 0.02) give −0.22 of −0.37, April and November −0.19, December to March +0.04.

2. **Should-fix, line 34.** "Stronger darkening" is backwards: the snow-free fit gives the brighter surface and more negative forcing (June albedo change +0.0155 against +0.0094); in April, November and December the all-days fit darkens while the snow-free fit brightens. That sign is the hemlock question put to Andria. Fix: "stronger brightening".

3. **Should-fix, lines 58–61.** "Right by month" is unsupported: December to March (mean weight above 0.5) net +0.04; April to November give −0.41. June is a summer month and gives −0.14; July and August −0.01. Fix: state these numbers.

4. **Should-fix, lines 51 and 39.** April's all-days term (−0.10) is also below both sources. "Not simply a blend" outruns the errors: assuming independence, snow-free minus all-days is 1.4 (April), 1.0 (May), 1.3 (June) and 4.5 (November) standard errors, and April to June carry −0.32 of the −0.37. Fix: add April and say "point estimates". Line 39's pooling sentence is untested; say so.

**Not worth doing.** A stop in the script that the columns add up. December snow-free reads −0.15 for −0.14; the rerun fixes it. Draw-level spread: the fitted-albedo column already gives a gap of −0.36.

**Limits.** No R: the per-cell shares, the 1e-9 identity and the binary forcing tables are unverified. Issue #30's comments are not in the repository. The `summarise()` reading rests on dplyr's documented behaviour and the arithmetic, not a run.

Files read: 12 in full, 8 in part; tool calls: 35.

*(Fable, science-reviewer role, 12 December 2026; saved verbatim by the main session.)*
