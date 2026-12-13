**Verdict.** No blocker; three lines can go; one rule needs recording.
**Hand check.** All 34 lin_cover_noloc series recomputed: 17 zero; 27 at most 0.12; seven higher, all direction 3, up to 0.2930. Stage test: (0.09+0.07)/2 = 0.08 on two of four groups; February's single block dropped. Code agrees.
**Deletions.**
1. R/cross_validation.R:236-239: `replace()` and the braces (-3 lines); a missing range already gives NA through `pmin`. The test's fifth case then needs a non-zero sill.
2. tools/cross_validate_buffered.R:134: `recycle0 = TRUE` does nothing (0 lines).
**Findings.**
1. Should-fix (record), tools/cross_validate_buffered.R:133-138 with helper 31-35 (about 12 lines): the ten-block minimum decides which direction-months enter the 838 km score, yet is not in the brief's approval; precedent is the far-cell check of 3 December.
2. Nit, 142-146: what the 838 km columns rest on is only printed; adding 'represented' to `cols` (152) saves the share, +0 lines.
3. Cost: +56 -5 against "about +5" and "a few lines".
Correct: `km` is the distance to the rows each split trains on (R/cross_validation.R:167-176). The refactored block count equals the old expression. Weights, eligibility, seed and one-SE rule unchanged.
**What the verification misses.** The stage test plants km. For the refactor, rerun the prepare specification at d741041. Reading the result: these are 590 km fits on a subset, not an 838 km buffer; fewer blocks widen SEs, favouring simpler models under the one-SE rule.
**Question for Chris.** Keep the ten-block minimum in the re-score (as built), or score every such row (about -12 lines; thin direction-months then carry full weight)?
