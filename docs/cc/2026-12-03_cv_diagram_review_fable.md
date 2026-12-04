**Verdict.** Build it as three real-data panels, not four. The four sentences are true to the code, but two panels as designed would mislead and one encoding is empty. No blocker.

**Benefit.** Andria sees which withheld cells chose the model, so she can judge the choice.

**Deletions first**

1. Panel 3 (schematic): it holds no data, is the slowest to draw, and its "block cards" invite the reading the brief forbids (blocked folds). One caption line instead; about 50 lines fewer.
2. Hollow symbols: the category is empty in the example. `feasibility.csv`, d2 April row: `nearby_cells` 373 = `nearby_scored_cells` 373.
3. CSV reads and the coordinate join: `holdouts.rds` already carries validation, directions and feasibility (`tools/cross_validate_albedo.R:239-242`).
4. Verification spec, README and changelog (55 lines): owed at merge only, not to show the figure from the worktree.

Roughly 115 script lines today against 235 designed. No new dependency (patchwork is already in `tools/plotting/plot_training_support.R:41`) and no new guard.

**Findings** (all should-fix)

1. **Panel 1 misleads.** One colour for all 563 withheld cells overstates how far outside the training range the choosing cells reach. Cells that choose, by distance outside the remaining training range:
   - under 0.02: 161 of 166
   - 0.02 to 0.05: 171 of 229 (by subtraction; 171 agrees with `nearby_coverage.csv`)
   - 0.05 to 0.10: 41 of 153
   - 0.10 or more: 0 of 15

   I counted these from `validation_cells.csv`; the totals, 373 and 190, match `feasibility.csv`. The fix adds no lines.
2. **Panel 4 hides its rule.** Excess MSE reaches 0.021 for the models with no location term, while the runner-up is 0.00018 plus or minus 0.00014, about 1% of a linear axis. The fix removes lines.
3. **Panel 2 reads as spatial blocking.** Withheld cells will form geographic clumps with purple cores. Caption only.
4. **Two build traps.** `membership_for()` takes three arguments (`tools/cross_validate_albedo.R:64`). `check_inputs()` is not needed and could stop the build.

Otherwise the files, columns and April example are as the design says, and Astra's hand check re-derives correctly. I checked against `R/cross_validation.R:32-34, 162-169, 222-238, 350-364` and decision 5 (`docs/cc/2026-11-26_cv_spatial_folds_decisions.md:26-29`).

**For the builder**

1. Order: map, then triangle, then choice panel. If the triangle slips, the existing `directions.pdf` already shows it for all three holdouts.
2. Follow `tools/check_cv_far_cells.R:11-19`, without `check_inputs()`.
   - Training rows, as the fits took them (`tools/cross_validate_albedo.R:307, 319-320`): `complete_rows(cal, 'apr') & !membership_for(holdouts, cal, 'd2')`.
   - Withheld cells: `holdouts$validation`, holdout d2, month apr.
3. Triangle and map share one colour scale: training grey; withheld orange where `km < 250`, else purple. The triangle adds both hulls and the arrow (17.2 degrees, `coord_equal()`). No hollow symbols, no rings.
4. Subtitles come from computed counts and must read: 563 of 2,808 withheld; 2,245 training, 373 nearby (choose), 190 distant (check only). Use words, not ids: "less open land, more summergreen".
5. Map caption: "Withheld by cover, not by place. No buffer: every other cell stays in training, including neighbours of orange cells. 250 km is a judgement. One of three holdouts, one of twelve months."
6. Choice panel:
   - x = `ifelse(difference == 0, 0, difference / se_difference)`, with a line at 1 (the rule, `R/cross_validation.R:360`). The winner is 0/0 and would otherwise vanish.
   - Print the value beside each point: expect 1.24 for the runner-up, 2.2 to 10.1 for the rest.
   - Order rows by coefficients; name them from `CV_LOCATION_K` and `CV_COVER_FORM` (`R/model_registry.R:101-102`), with RMSE so standard-error units are not read as an accuracy ranking.
   - Show `cover_elev` as "not eligible: one fit failed".
   - Caption: "Errors weighted to the past's outside-range mixes. Standard errors: a rule of thumb from resampling 5-degree blocks, which never decide what is withheld. Fragile: on distant cells the same model leads, simpler ones 1.3 to 1.6 standard errors behind."
7. Check by eye: no coloured point inside the bold hull; no purple cell touching a grey one; 14 points, only the winner left of the line. No `stopifnot`.

**Not worth doing.** Past mixes in the triangle; far-check points in the choice panel; triangle grid lines; drawing the cut line; other months or holdouts.

**Question for Chris.** Merge the script, or keep it as a one-off in the worktree? Until he says, it stays unmerged with no spec.

**Not checked.**
- RDS contents (inferred from the code that writes them).
- Nothing was run or rendered.
- Whether the config loads stand-alone for the map window.
- Which far-check run is the record: I used `cv-far-cells-4`, which reproduces the draft's 1.33 to 1.56.
- The protocol beyond a search; the questions file and regression contract were not read.

**Paths**
- Worktree: `/home/expert/Documents/contracting/Andria/paleo-RF-wt/cv-diagram`
- Outputs, including `directions.pdf`: `/home/expert/Documents/contracting/Andria/paleo-RF-verify/1d31cfc/.rundirs/cv2-holdouts/output/cross_validation_v2/`
- Far check: `/home/expert/Documents/contracting/Andria/paleo-RF-verify/b140008/.rundirs/cv-far-cells-4/far/far_scores.csv`

Files read: 24 (17 in full); tool calls: 43 including this hand-back.
