What this is: Fable's independent code review of the hemlock snow comparison (diff a182855..555c764), 4 December 2026. Who wrote it: Fable (Claude, science-reviewer role), read-only.

**Verdict.** No blocker. The arithmetic matches script 8; the refactor preserves behaviour by reading and the spec's byte comparison is the right proof. Merge after the cuts below, one test line and a passing candidate spec.

**Benefit.** One reviewed monthly table of whether snowy or snow-free calibration changes the northeast hemlock-decline forcing.

**Deletions.**
1. `tools/compare_cv_hindcasts.R:77` sources the run-manifest file, which `R/hindcast_comparison.R:13` now brings. Removes 1.
2. `row_key` and `HEMLOCK_INTERVAL` (same tool, lines 133 and 86) are repeated verbatim in `tools/compare_hemlock_snow.R:74,54`. Define each once in the shared file. Net removes 2.
3. Optional: `runs_with_month()` (shared file, 238-240) is one `%in%` with one caller; inlining removes about 5. Keep `common_cells()` (245), agreed inline, for the tests.

**Hand check.** Two cells, areas 1 and 3, kernels −1 and −2: step forcings 1+1+1 = 3 and −4+2−6 = −8; mean (3−24)/4 = −5.25 W/m²; albedo change 0.0225; the test agrees. `vegetation_forcing()` equals script 8's line 111 on `R/differences.R:143`: (younger − older) × older ice-free share × 100 × kernel; brighter gives cooling. Real data: the trial's 36 all-days numbers (both changes and saved forcing, twelve months), 83 cells and area equal the verified 16 November tables (`paleo-RF-verify/6faebe3/.rundirs/cv-hindcast-comparison/comparison/`) to 15 digits. For all 68 forcings, −forcing ÷ (100 × change) agrees within 6% per month across runs and columns (0.49 January, 2.57 June, 0.32 December), so the fitted column plausibly carries the same kernel, scale and sign. The standard-error formula is right.

**Findings.**
1. Should-fix, adds 1. The ice factor is never exercised: the unit cases have no ice or no change (`tests/test_hindcast_comparison.R:167,180`) and the northeast has none (0 of 996 cell-months, `paleo-RF-verify/6faebe3/.rundirs/cv-hindcast-comparison/check_06.log:38`). Add `vegetation_forcing(0.32, 0.30, 0.25, -2)` equals −3.
2. Should-fix, no lines. No recorded evidence at the tip yet: the trial record names commit 9c8b25f with uncommitted changes, and the candidate spec has not run.
3. Nit. `docs/cc/verification/2026-12-04_hemlock-snow-comparison.R:9-10` says the forcing is byte-identical; the files' MD5 sums differ, only the values agree.

**The five open points.** All acceptable. Reproducing every step implies the step sum (no ice, one kernel per cell-month). Moving `write_table()` avoids a duplicate; the byte comparison covers it. Sourcing the run-manifest file is harmless.

**What the verification misses.** Nothing external checks the snowy and snow-free rows beyond the tool's three stops.

**Questions for Chris.** Which forcing column carries the result? The snowy September row gives −0.64 simulated against −0.96 fitted. Options: fitted, simulated, or both unranked, as now. Should the snowy June and September rows be marked as weak (standard errors four to five times the snow-free ones)? Nothing marks them now.

**Line cost.** Measured +294 net against +227 estimated: new tool +138 (110), specs +80 (55), shared file +63 (43), tests +35, README +1, cross-validation tool −23.

**Not worth doing.** `--fill-missing` (fails clearly; 2 lines when needed). A duplicate-statistic stop (repeated rows show it). Converging the ice tool's reader (`tools/compare_ice.R:85-90`).

**Not checked.** Nothing was run; figure identity; the snowy fits' northeast support.
