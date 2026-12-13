What this is: Fable's independent code review of the buffered cross-validation (git diff 1600d82 9775754), 10 December 2026. Who wrote it: Fable (Claude, science-reviewer role), read-only.

**Verdict.** Sound: no defect found in ring, grouping, feasibility, pooling or nearby parity. Cut 22 lines (tool 154 to 141), settle one unapproved guard, add two assertions.

**Benefit.** A second model choice that cannot lean on neighbouring training cells, reported beside protocol 2's.

Paths (worktree /home/expert/Documents/contracting/Andria/paleo-RF-wt/buffered-cv): tool = tools/cross_validate_buffered.R; shared = R/cross_validation.R; test = tests/test_cross_validation_stages.R; spec = docs/cc/verification/2026-12-10_buffered-cv-prepare.R.

**Hand check** (code agrees).
- Ring, 45.5 N, 250 km: 2° north = 222.4 km and 3° east = 233.8 km leave, 3° north = 333.6 km stays; strict `<`; mask built once per group, so month-missing members still exclude (tool:22-24, 51).
- Feasibility, 838 km, direction 2, December: 743 and 730 rows fail 748, one split has no scored cell, the fourth passes on 11 pooled blocks. At 0 km training rows equal protocol 2's.
- Pooling: (0.01 + 3 × 0.09)/4 = 0.07, not 0.05; asserted.
- Seeds 1243062110 to 1243062112; split extents identical across the three logs.
- Moved text identical, except `ids` gains `calibration_row` and selection is matched to frozen rows (shared:481, 486); Sol's trial: 14 nearby files byte-identical.

**Deletions.**
1. tool:90-99: a four-line loop over `unique(omitted$split)` prints the same (−6).
2. shared:457-459, tool:124: only for a run with no feasible split-month; all 36 direction-months are feasible (−3).
3. tool:26-27 repeats R/paths.R:118; `pipeline_paths()`, as tools/check_cv_far_cells.R:25, creates nothing in a finished run (its directories exist) (−2).
4. tool:32, 36, 110: bad input already stops; every saved cut is 0.8 (−3).
5. tool:41-42: `setNames` redundant, vapply names character input; tool:146-148: per-command counts (−2).
6. spec:13-15 and its check: part of the registry test, located by a comment's text; registry untouched (−4).
7. shared:156-157: zero rows already worked, with an sf warning (tests/test_cross_validation.R:22); cut (−2), or drop that test's stale `suppressWarnings`.

**Findings.**
1. Should-fix, tool:31: unapproved guard (out-dir equal to run-dir). It prevents overwriting the finished `holdouts.rds`, orphaning every saved fit; needs Chris's explicit approval, else −1.
2. Should-fix, test:222: `distance >=` passes even if geometry were copied from protocol 2. Add `any(cells$distance > nearby$distance[matched(cells)] + 1e-6)` (fixture: 0.095 against 0.052) and `identical(zero$groups, buffered$groups)` (+0).
3. Should-fix, test: nothing asserts the finished run is untouched; compare the MD5 of its files before and after prepare, fit and score (+2).
4. Nit: tool:67 `max(CV_COEFFICIENTS)` instead of 748 (0); shared:8-11, 165 header still says "No geographic buffer" and `excluded` is unexplained (+2); tool:46, 49, 93 shadow `tail`, `split`, `summary` (0).

**Question for Chris.** One non-converged fit in any split-month makes a model ineligible (protocol 2's rule, kept). At 590 km model 8 has 773 rows for 748 coefficients (direction 1, group 4, December). Keep, or revisit after the fits?

**Not worth doing.** Score-stage record; nearby MD5 re-check at fit and score; unit test of the 748 side; separate test file.

**Not checked.** No git or R: base read from the verification worktree at d7ea2e3; RDS contents; `reshape()` memory with the extra id; verify_change.R quoting.
