What this is: Fable's independent code review of the varying-coefficient candidate (6effb04..6bc48d1), 10 December 2026. Who wrote it: Fable (Claude, science-reviewer role), read-only.

**Verdict.** No error found by reading: arithmetic, append logic and indexing are right and follow the approved design. Change one spec assertion before the run; three lines can go; additions exceed the approved count.

**Deletions (−3 lines).** Spec `docs/cc/verification/2026-12-04_varying-candidate.R:21`: `p2` is `cv_file`. Spec `:45`: nothing in this change writes `seeds.csv`. `tools/cross_validate_albedo.R:399`: `coefficients` only renames `CV_COEFFICIENTS`; use that at `:402` and `:431`.

**Hand check.** 157 = 1+99+49+4+4; no ordering depends on it (no count lies between 151 and 198). Test fixture (A=1, sd(ET)=0.1), cells at z(y)=−1 and 0: weights ¼, ¾ give −0.00521. Code agrees. Real April generator: logit change 0.272·z(y), zero at 52.6°N, −0.24 to −0.10 in the northeast. Fifteen scores: columns scored separately and appended rows keep row and block order (`R/cross_validation.R:255-267`), so the resamples are unchanged; the varying draws have their own named seeds.

**Findings.**
1. Should-fix, 0 lines. Spec `:37` requires a finite candidate score. One non-converged fit in 36 (protocol 2 had one in 540) fails the report although the code is right, and stops before the recovery table (`:46-58`) is written. Drop the term; `:40` prints eligibility.
2. Nit, −1 line. `tests/test_cv_separation.R:103-106` tests z(y)=−1 and 0 only, not the sign change Chris chose. The existing three-cell `fixed` gives changes −0.5, 0, +0.5 and contrast +0.0364.
3. Cost, hand-counted: code and tests +85/−32 (approved 66/26); spec +85 (approved 49); about +220 against +175 once the tool's report and changelog exist.

**What the verification misses.** PASS shows mechanics; the planted-truth table is printed, never asserted. Recovery is judged in the northeast only, where the planted slope is negative throughout: the easiest case. The `varying` branch of `separation_recovery` has no no-fit test.

**Questions for Chris.** Were the 540 saved fits (6 November) made on the machine making the 36? Comparability rests on one refit within 1e-6 (spec `:59-65`); meanwhile one, checked last. After the merge any tool looping over `CV_MODELS`, the buffered design included, fits sixteen. Intended?

**Not worth doing.** Term stamps; a real-table check of 157; a clearer error if the candidate wins; sharing the summary loop of `tools/check_cv_separation.R:224-232`.

**Not checked.** Nothing run; counts approximate; mgcv's by-variable rule from memory; scripts 5 and 6 with the candidate.
