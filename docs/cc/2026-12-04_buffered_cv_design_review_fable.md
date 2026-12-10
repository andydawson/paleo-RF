What this is: Fable's independent review of Astra's buffered cross-validation design, 4 December 2026. Who wrote it: Fable (Claude, science-reviewer role), read-only.

**Verdict.** Revise before building: folds sound, but more is moved and added than needed, up to 2,304 fits start before feasibility is read, and the precedent argues against 250 km in winter.

**Benefit.** A model-choice score with no training cell within 250 km of any scored cell.

**Question 1: deletions first**
- **Move 56 lines, not 129.** Lines 111–115, 275–292, 317–325 and 399–422 of `tools/cross_validate_albedo.R` (geometry, fit-and-predict, candidate loop, score core) serve both scripts. Lines 31–103 are run-folder plumbing: the buffered script needs a third, which three tools already get by sourcing the tool (`tools/check_cv_far_cells.R:18`); moving it ties `R/cross_validation.R` to configuration and paths.
- **No `R/buffered_cv.R`.** Its three functions are one script's body. The fit stage already trains on `!membership` and tests the frozen rows (`:313–316`), so buffered splits run through the shared loop and score core; new science is a grouping function and a one-line mask.
- Three tests repeat existing ones (failed candidate, sixteen candidates, random state).

**Question 2: science**
- Whole tail out, ring round each group, departure recomputed, pooled scoring, separate choices: right. Read the difference beside `chosen`: wide errors favour the simplest model.
- **250 km is defensible only as "two grid rows".** At 200–300 km the semivariance of the chosen model's held-back errors is 0.37–0.53 of its value at 500–600 km in all nine December–February series, against 0.6 or more in 24 of the other 27 (ratios from the cheap check's `semivariogram.csv`, cv-autocorr-check-4; undetrended, so not a range). The methods must say so and give achieved distances.
- **Precedent.** Valavi buffers single points and sizes blocks from predictor variograms; Roberts (blocking in both spaces), Ploton and Telford–Birks fit better. All put the buffer at the autocorrelation range: cite them for the mechanism, never for 250 km.

**Question 3: risks**
1. Should-fix: one sequential job. Feasibility is unread before fitting, and five of six slots idle (protocol 2: 540 fits, 974 fit-minutes recorded).
2. Should-fix, removes fits: a split-month with no scored cell still gets sixteen fits; direction 3's (less summergreen) 61 Arctic cells have no albedo in November–January (protocol 2's `validation_cells.csv`).
3. Risk: removing neighbours only deepens cells; direction 3 (7.5% of weight, a third of fits) has 96% of its weight within 0.02 of the range.
4. Risk: December, direction 3: 166 spare rows against a ring roughly counted at 50–80 cells.
5. `cv_scoring_rows()` (`R/cross_validation.R:32–34`) would score no buffered row: test the frozen `selected`.

**Hand check.** At 45.5°N two cells north (222 km) and three east (234 km) leave training; three north (334 km) stays. Errors 0.01 (one cell) and 0.09 (three cells) pool to 0.07, not 0.05 (`R/cross_validation.R:255–260`).

**Question 4: lines and load.** Moved 129 → 56; shared new 50/6 → 30/2; buffered code 160 → 95; tests 80 → 55; records 190 (280 staged). Total with moves +609/−138 → +426/−61. Up to 2,304 fits; fewer after item 2.

**Verification misses.** With a 0 km buffer, prepared geometry must equal protocol 2's frozen rows (no fit). Per split-month: nearest training cell at least 250 km; training rows no more, cover distance no less, than protocol 2's.

**Questions for Chris.** (a) One job, or prepare, fit and score commands, so that feasibility is read first and six slots are used? Meanwhile one job. (b) Keep 250 km, or read the prepare table at 500 km first? Meanwhile 250 km ("stands meanwhile", 3 December).

**Not worth doing.** Fits at a second radius; a cluster bootstrap; a map projection (sphere positions in km suffice).

**Not checked.** No R; ring sizes and range retreat unmeasured; literature from memory.
