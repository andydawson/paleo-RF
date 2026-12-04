What this is: Astra's revised design (shared functions in R/hindcast_comparison.R plus a short comparison script), 4 December 2026, after Chris rejected the first. Who wrote it: Astra (OpenAI Codex, gpt-6-astra), read-only.

**Verdict.** Extract the small shared operations; add one dedicated comparison script.

**Benefit.** Andria gets a monthly comparison of how the three calibrations change northeast hemlock-interval albedo and vegetation forcing.

**Functions.** Line numbers refer to `3ce8c27`. Put extractions in `R/hindcast_comparison.R`; preserve operation order.

| Signature | Existing/new; CV lines replaced | One purpose |
|---|---|---|
| `read_noted(file, reader=readRDS)` | Existing, move 106–110 | Read an input and record its path. |
| `read_product(run, id, month=NULL, reader=readRDS)` | Existing, move 111 | Read a catalogued run product. |
| `open_run(dir, fill_missing)` | Existing, move 112–115 | Load settings and establish paths. |
| `check_saved_predictions(fit, cells, saved, name, month)` | Extract 366–367 | Check saved deterministic predictions against their fit. |
| `hemlock_change(old, young, area)` | Extract expressions at 373, 375–376 | Return weighted endpoint means and their cellwise change. |
| `common_hemlock_cells(products, month)` | New; replaces none | Select complete histories shared by participating runs. |
| `hemlock_month(point, summary, pairs, month, cells)` | New; replaces none | Assemble one run-month’s albedo and forcing results. |

Reuse unchanged:

- `step_sum_gap(steps, ends)`, already called at CV313.
- `check_full_month_rows(fit, data, month)`, CV361.
- `assign_forcing_periods(forcing_by_cell, ages_sub, slice_ages)`, CV234–235.
- `period_cell_months(forcing, column)`, CV255.
- `separation_northeast(data)`, `cell_areas(diffs)` and `area_of(cells, areas)`.

CV keeps its strict availability checks. Its readers, fit checks, endpoint means and period arithmetic become shared; imposing the new intersection policy on CV would change its behaviour.

**Script.** `tools/compare_hemlock_snow.R` takes four positional paths: output, all-days, snowy, snow-free. Read configurations, calibration tables, point predictions, simulation summaries, forcing and monthly fits through those readers.

Loop over calendar months, selecting runs by configured months. July/August therefore have two participants. Require matching settings apart from statistic/months. Within each month, match by coordinates and age; retain cells with exactly four finite prediction slices and three finite forcing steps in every participant. Check matched cover, elevation, area, ice and kernel values; report retained/excluded counts. Explicitly require steps ending at 5500, 5000 and 4500: `assign_forcing_periods()` alone infers completeness from available rows.

On those cells:

- Compute endpoint albedo changes separately from deterministic predictions and saved simulated means.
- Sum saved `rf_hadgem_veg_part`. For deterministic forcing, apply the existing equation `100 * rk_hadgem * (young-old) * (1-ice_frac_old)` using saved adjusted fractions. Area-average cell sums over the same denominator.
- Check each fit against its own calibration and all four deterministic slices. Check reconstructed simulated vegetation steps against saved differences; retain the saved-step telescoping check on ice-free histories.
- Record `coef(fit)["ST"] - coef(fit)["ET"]`, labelled logit change per unit cover exchanged.

Write **one 34-row CSV** containing counts, area, both albedo changes, both forcing estimates and coefficient contrast; write input paths/checksums, settings and code version to `record.txt`. No new draws.

**Hand check.** Two ice-free cells, areas 1 and 3; kernels −1 and −2 W m⁻² per 0.01 albedo. Histories `.30,.29,.28,.27` and `.20,.22,.21,.24` give changes −.03 and +.04. Regional change is `.0225`; forcing is `(3−24)/4 = −5.25 W m⁻²`. Remove one intermediate step from cell B in one participant: every participant retains A alone, giving −.03 and +3. Also assert zero-change forcing and July participation.

**Verification.** Through `verify_change.R`, run pre-refactor and candidate CV tools on identical inputs/environment; require byte-identical five CSVs and four PNGs. Preserve summation and input-record order. `record.txt` necessarily changes timestamp/commit/branch/dirty fields; compare everything else exactly. Run focused tests and the three-run comparison. Legacy anchors cannot establish the new arithmetic.

**Estimated physical lines**, including comments; generated reports excluded:

| File | Relocated +/− | New +/− |
|---|---:|---:|
| `R/hindcast_comparison.R` | +15/0 | +80/0 |
| CV tool | 0/−15 | +12/0 |
| New comparison tool | 0/0 | +65/0 |
| Existing hindcast tests | 0/0 | +35/0 |
| Dated verification spec | 0/0 | +45/0 |
| `README.md` | 0/0 | +2/0 |
| Saved revised design | 0/0 | +65/0 |
| **Total** | **+15/−15** | **+304/0** |

**Not worth doing.** Additional period tables, support reports, swaps, figures or modes.

**Limits.** No execution or RDS inspection; existing interval question remains open, while this task uses 6–4.5 ka.

Files read: required packet/rules/code/tests/verification, configs, questions, protocol, differences/kernels/random helpers and scripts 6–8; tools: 28 read-only shell calls plus delegated inspection; no R, web or writes.