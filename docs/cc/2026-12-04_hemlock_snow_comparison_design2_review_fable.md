What this is: Fable's independent review of Astra's revised design for the hemlock snow comparison, 4 December 2026. Who wrote it: Fable (Claude, science-reviewer role), read-only.

**Verdict.** Arithmetic sound; structure not yet lean. Build after these cuts; one addition needs Chris's decision.

**Benefit.** One reviewed table showing whether snowy or snow-free calibration changes the northeast hemlock-decline forcing, by month.

**Hand check.** The design's case is right: 0.0225 albedo; (1×3 + 3×−8)/4 = −5.25 W/m²; signs right. With a step of B missing, `period_cell_months()` (`R/hindcast_comparison.R:52`) leaves A alone: −0.03, +3. Real data: the scratch all-days row matches the 16 November comparison in all twelve months to two decimals.

**Deletions.**
1. Should-fix, removes about 65 lines. `hemlock_month()` and `common_hemlock_cells()` have one caller; the CV tool cannot use them: the rejected mode moved into `R/`. Three finite steps imply four finite slices (script 6:45–58), so the cell rule is one `Reduce(intersect, …)` on `period_cell_months()` output; the rest belongs in the script. Truly shared: readers, saved-fit check, endpoint change.
2. Should-fix, removes about 15: the cover, elevation, area, ice and kernel value checks and the explicit-steps requirement. The run records give identical checksums for the past cover, ice raster, grid and HadGEM3 kernel all three runs read; the settings files differ only in statistic and months; script 7a:40–44 guarantees the steps.

**Keep or fix.**
3. Keep `check_full_month_rows()`: these runs' fits were copied in (SEEDED.txt) with `allow_stale = TRUE`; no other check ties each fit to its own calibration table.
4. `FILES_READ` (CV line 105) must move with `read_noted` or it fails; move the record lines (571–581) too. Net zero.
5. Adds 2: the coefficient contrast needs its standard error and direction (summergreen minus evergreen, open land fixed, whole domain).

**Question for Chris: deterministic forcing.** Saved forcing alone is not enough in winter: in the 16 November table fitted and simulated changes differ by up to 0.001 albedo, about 0.1 W/m², while snowy January and February are +0.09 and +0.05. Showing both albedo changes flags this but gives no forcing (kernels differ by cell: the hand case would give −3.94, not −5.25). Option A, meanwhile: no new quantity. Option B: a second column through `period_cell_months()`, checked by reproducing the saved steps with the same expression; about +15 lines.

**Byte-identity proof.** Sound and cheap (the 16 November verification took 11 minutes), provided the reference comes from the pre-refactor tool at the base commit with `--fill-missing`. It cannot show a moved check still stops: add one unit test (+4).

**Verification misses.** The all-days prediction tables are byte-identical to the 16 November loc100_linear run's, so the new tool's all-days rows must reproduce that table; cells and area must match across runs (+10).

**Lines (moved; new).** `R/hindcast_comparison.R` +25; +15. CV tool −25; +5. New tool +85. Tests +20. Two specs +55. README +2. Design +65. About +247 new; the design as written is nearer +345 than +304.

**Not worth doing.** Period tables, support columns.

**Not checked.** Nothing was run. Code identity of 50649fb and 85057e2 (line counts match; `git diff` settles); snow-free SEEDED.txt.
