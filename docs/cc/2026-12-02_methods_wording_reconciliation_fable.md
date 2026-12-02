# Reconciliation with Astra's review of the methods draft (Fable, 2 December 2026)

One round, read only; nothing was run. I read Astra's review in full and re-checked the points below against the code.

- Astra's review: `/home/expert/Documents/contracting/Andria/paleo-RF-wt/plans/docs/cc/2026-12-02_methods_wording_review_codex_gpt6astra.md`
- Draft: `/home/expert/Documents/contracting/Andria/paleo-RF-wt/plans/docs/cc/2026-11-29_methods_draft_from_code.md` ("L92" is its line 92)
- Code: worktree `/home/expert/Documents/contracting/Andria/paleo-RF-wt/plans` (chris-dev `50649fb`); every `file:line` is relative to it.

**Outcome.** The two reviews agree on every point both cover, and there is no dispute of fact. Astra found three things I missed; all are confirmed. I withdraw three of my own suggestions. Several of my points Astra did not cover; they rest on my reading alone (section 5).

## 1. Agree

Checked by both of us unless marked.

- **Run statement and stale statuses (Astra 1; my 1 and 2).** The present configuration selects `loc100_linear`; the `d0ed354` run used model 8; the `1d31cfc` run used an override; the default change ran no pipeline script. Astra confirmed model 8 from that commit's configuration; I inferred it from the spec, so that fact is Astra's check alone.
- **Denominator of the monthly mean (Astra 2; my 4).** Months with no value drop out. I re-worked Astra's example: it is the case in `tests/test_forcing_breakdown.R:4-35`, and gives 0.18.
- **Only totals telescope; delete "and insolation"; month length is the real omission (Astra 2; my 4).**
- **Young-slice ice (Astra 3; my 12).** Constant ice gives no ice-change term but still scales the vegetation part by the ice-free share (`R/differences.R:143`).
- **Cross-validation weighting order and base seed (Astra 4; my 11).** The restriction to outside-range cells comes after the equal weights (`tools/cross_validate_albedo.R:145-158`, which I had not opened before).
- **Snow-class year weighting (Astra 5; my 10).** I re-worked Astra's example: snowy mean 0.76, share 0.5, all-days 0.48.
- **Effective radiative forcing (Astra 6; my 5).** I prefer Astra's sentence, which uses the decision's own words.
- **L110 interpolation claim (Astra 7; my 3).** The old raster was interpolated to time slices by an undocumented procedure; "only" overgeneralises.
- **Citations and "nested-in-spirit" (Astra 8; my 7 and nits).** Our line numbers for script 5 and the handover agree.
- **Monte Carlo noise.** Astra's hand check notes the forcing uses draw means and so is not free of it; that is my finding 8.
- **Far-cell figures.** The verification pins the choice, the far score and the 93.9% share. It does not pin the 1.33 standard errors or the 153 resamples.
- **Not worth doing.** A guard for the youngest-pair readvance, duplicate arithmetic tests, and a new area framework for NADI-1.

Unchecked by both: every number, the input files' contents, and the published references.

## 2. Dispute

Two small points; neither is a dispute of fact about the code.

- **"The full-run report includes numerical breakdown tests" (Astra 1, consequence).** The report's three checks are test files run on hand-made tables (`docs/cc/verification/2026-11-21_gate-final-full_report.md:30-32`; `tests/test_forcing_breakdown.R:14-19`). The only checks on the run's own numbers are inside the scripts, chiefly script 10's stop when its parts do not add to script 9's totals (`scripts/10_forcing_breakdown.R:94-103`). Astra's corrected wording ("completion and internal checks, without an external numerical reference") is right as it stands; only the supporting sentence overstates.
- **A new test of the combined cross-validation weighting order (Astra, verification section, offered conditionally).** I would not add it. Each stage is already tested (`tests/test_cross_validation.R:40-49, 76-87`), the joining step is four lines both of us read (`tools/cross_validate_albedo.R:155-158`), and the calculation is finished and frozen. This is a judgement of proportion for Chris, not something a run would settle.

One difference of label only: I rank the run statement a blocker and Astra a should-fix. It is first in both lists.

## 3. Found by Astra, missed by me: all confirmed

- **Scores are renormalised over the groups that have withheld cells.** `R/cross_validation.R:222-226`; tested at `tests/test_cross_validation.R:40-46`. L197 omits it.
- **The one-standard-error rule works on mean squared error; RMSE is only reported.** `R/cross_validation.R:356-358, 366`. L201-202 do not say which scale the "3.5 standard errors" is on.
- **"Does not check numbers" (L10) is better said as "no external numerical reference".** Confirmed, with the precision in section 2.
- **The old `config.R` hash belongs to `eb2f2e0`.** Keep it labelled so and add the hash at `50649fb`.
- **Existing tests already cover the corrected statements.** `tests/test_forcing_breakdown.R:4-42`, `tests/test_cross_validation.R:40-61, 76-87` and `tests/test_bluesky_albedo.R:84-93` all say what Astra says.
- **NADI-1 area convention.** Conservation holds with the tool's own cell areas; with script 7a's spherical areas, ice totals come out 0.5 to 0.8% smaller (`tools/build_nadi1_fractions.R:38-42`). Worth half a clause at L63.
- **Three questions I had only as wording fixes** (which run supplies the paper's numbers; CACK's polar-night months; the young-slice ice convention). They are in section 7.

## 4. Mine, changed after reading Astra

- **Withdrawn: my verification items 1 and 2** (telescoping and sign asserted on the run's table). Astra is right that the arithmetic is already tested; telescoping follows from each pair's total, and the sign from the kernels' signs.
- **Withdrawn: my verification item 3 and the "after re-projection" clause in my finding 3.** `tools/compare_ice.R:131-134` already records that the re-projection changes NADI-1 fractions by at most 3e-8, which is single-precision rounding.
- **Reshaped: my verification item 4.** The size of the Monte Carlo error can be read from any saved run by comparing script 6's two tables (fitted mean and draw mean). It needs no new run and no new check, and belongs to question 6 below.
- **Lowered to a nit: my finding 9.** Astra is right that the draft does not claim monotone retreat. What remains is saying which slice is replaced.

## 5. Mine alone

Astra did not cover these, so no second reviewer has checked them.

- L111 says the pipeline does not interpolate in time; the readvance rule does (`R/differences.R:47-53`).
- Two unmarked open points on kernels: the same kernel for every slice, and kernel positions never checked independently.
- "Convergence is checked" (L94): script 4 prints and does not stop.
- The evaluation is in-sample (L97).
- "Spreads reported instead" (L238): most were run with model 8, none with the present configuration.
- The 0.0003 figure (L156) is from a model 8 run.
- Why the snowy run leaves out July and August; "the data do not support it" (L101).
- Unequal period lengths, unmarked (L166).
- Records: two standing questions not yet in the questions file; `README.md:35, 99`.
- `config.R` citations one line late from line 69 on.
- The deletions in rows 14 to 16 below, and my nits.

## 6. Consolidated action list for the draft

| # | Draft lines | Action | Backed by | Lines |
|---|---|---|---|---|
| 1 | L10-13 | Replace with the merged run statement (below); keep both hashes | both | -1 |
| 2 | L92-93 | One prediction-model bullet (my finding 2) | both | -1 |
| 3 | L182, L209-215 | Drop branch references; far-cell check as verified, with the two unpinned figures marked (my finding 2) | both | -2 |
| 4 | L224 | Andria's question stays open; `config.R` uses `loc100_linear` meanwhile (my finding 2) | both | 0 |
| 5 | L165-173 | Merged aggregation steps (below); [open] names month length only | both | +1 |
| 6 | L70 | Merged young-slice ice wording (below) | both | 0 |
| 7 | L185-201 | Merged cross-validation wording (below) | both | +1 |
| 8 | L44, L98-99 | Astra's snow-class sentence (its finding 5) | both | +1 |
| 9 | L79, L170 | Astra's sentence on effective radiative forcing, adding "at the top of the atmosphere" | both | +1 |
| 10 | L110-111 | Merged interpolation wording (below) | L110 both; L111 Fable only | +1 |
| 11 | L96-97 | Delete "nested-in-spirit"; Astra's statistics sentence with the corrected citation; add "in-sample" | both; "in-sample" Fable only | 0 |
| 12 | throughout | Handover lines; `config.R` lines from 69 on move one down; other citations in my table | handover both; rest Fable only | 0 |
| 13 | L94, L73-80, L230-244, L166 | Convergence wording; two kernel [open] lines; Monte Carlo sentence and the "spreads" list; unequal periods (my findings 5, 6, 8, 13) | Fable only | +6 |
| 14 | L216, L176, L53-55 | Delete (my deletions 4 to 6) | Fable only | -5 |
| 15 | L156, L202-205, L210-212 | Move results out of the methods bullets, if Chris agrees (question 2) | Fable only | -8 |
| 16 | L99, L101, L156, L63, nits | July and August reason; "not good enough to support it"; the figure's configuration; NADI-1 area clause; ids, "8 threads", quotes, glosses | Fable only; L63 Astra | 0 |

Net: about +2 lines, or about 6 fewer if row 15 is accepted. Outside the draft: about 6 lines added to the questions file, and three zero-net edits (`README.md:35, 99`; the comment at `scripts/9_forcing_barplot.R:102`). No guard, option, status word, document type or dependency is added.

**Merged wordings where the two reviews differed.**

- **Run statement (row 1).**
  - "The present configuration (`config.R` at `50649fb`) selects `loc100_linear`, by Chris's decision of 29 November. It has not been run as it stands: the change was checked by configuration tests only (`docs/cc/verification/2026-11-29_model-default-loc100_report.md`)."
  - "Two earlier complete runs of scripts 1 to 10 stand nearest to it: at `d0ed354` with model 8, and at `1d31cfc` with `loc100_linear` set by override and base seed 1549466984, before the ice-source setting, the second split rule and the 10 to 11.5 ka label existed. They establish completion and the pipeline's own internal checks. Neither has an external numerical reference."
  - "Each number below names the configuration it was measured on."
- **Aggregation (row 5).**
  - "2. A cell-month with no row for some pair of a period is dropped for that period; within 27 to 74 N every cell has all 25 slices, so at present this drops nothing."
  - "3. For each cell and kernel, pair forcings are summed within the period; a pair with no value makes that cell-month's sum missing. Total variants telescope to the period's endpoint albedo change multiplied by that month's kernel; the vegetation and ice parts do not."
  - "4. The cell's period sums are averaged over the months that have a value, with equal weight; month lengths are not used. CACK has no value in polar night, so there its mean covers fewer months than HadGEM3's and CAM5's."
  - "5. Domain means use the areas of the cells that have a mean. Global equivalents divide the summed flux anomaly by Earth's area, so a cell with no value adds nothing."
- **Young-slice ice (row 6).** "**[open]** The land-cover product flags no ice at 50, 200 and 500 BP, while the ice fractions used for the forcing (old raster and NADI-1 alike) keep the 1 ka ice there. Constant retained ice gives no ice-change term, but still reduces the vegetation contribution through the ice-free fraction. The young-slice ice convention remains unresolved."
- **Cross-validation (row 7).** "Each historical slice and month receives equal weight before the outside-range mixtures are picked out; within a slice, weights follow ice-free area. A slice with more outside-range area therefore weighs more. Group mean squared errors are combined with these frozen weights, renormalised over the groups that have withheld cells. The one-standard-error rule works on paired differences of mean squared error; RMSE is its square root, reported for readability. Base seed 1549466984 generates a separate seed for the block resampling, recorded as 1978221365."
- **Interpolation (row 10).**
  - "**In space:** the land-cover input was spatially interpolated upstream. Tools in this repository aggregate three inputs to the 1 degree cells (MODIS albedo, elevation, NADI-1 ice fractions). The pipeline matches the prepared tables by cell centre and extracts ice fractions and kernels at cell locations."
  - "**In time:** albedo is hindcast at each slice and differenced between consecutive slices. The supplied old ice raster was interpolated to the time slices upstream by an undocumented procedure [open]. The readvance rule replaces a slice's ice fraction by the mean of its two neighbours (section 4). NADI-1 snapshots are matched by age, and its 1 ka ice is carried to 500, 200 and 50 BP."

## 7. Questions for Chris or Andria

These stay open; neither review settles them.

1. **Chris: which run supplies the paper's numbers?** (Astra.) Options: the run of 7 November with the selected model, or a later run with an identified configuration. His own note lists a full run after the new methods are in (`docs/cc/2026-11-27_handover_to_laptop.md:80`). Meanwhile `config.R` selects `loc100_linear`, and no run of it as it stands exists.
2. **Chris: should the methods bullets carry results?** (Fable.) Options: methods only, or results kept with their configuration named. Meanwhile the draft mixes them.
3. **Chris or Andria: how should CACK's polar-night months be treated?** (Astra.) Options: keep the average over available months and say so, or count them as zero as HadGEM3 and CAM5 in effect do, which is a code change needing approval. Meanwhile missing months leave the denominator.
4. **Andria: what ice should the young slices carry?** (Astra; already asked, `docs/cc/questions_for_andria_scientific.md:630`.) Meanwhile the 1 ka ice is carried to 50 BP.
5. **Chris, then Andria: does the paper still report the eight-model AIC ladder and the seven experiments?** (Fable.) The prediction model is no longer one of the eight. Meanwhile script 4 fits them on every run.
6. **Chris: mean of 100 draws, fitted mean, or 1,000 draws for the forcing?** (Fable; Astra notes the noise.) Meanwhile draw mean and random seed. The size of the noise can be read from a saved run.
7. **Chris, for the snow plan: is the July and August stop still wanted?** (Fable.) Meanwhile the snowy run stops unless those months are left out.
8. **Andria: the same kernel for every slice, and the unequal period lengths.** (Fable.) Both were asked and not answered (`docs/cc/questions_for_andria_scientific.md:954-959, 1132-1136`). Meanwhile the kernel is fixed and each bar is a total over its period.

## 8. Not worth doing

- A test of the combined cross-validation weighting order (section 2).
- My three withdrawn verification items (section 4).
- A guard or a methods sentence for the youngest-pair readvance: both ice sources carry the 1 ka ice to 50 BP, so it cannot occur.
- A new area framework for NADI-1; the clause at L63 is enough.
- Re-proposing the kernel-position spot check, which Chris declined on 20 November. The draft only marks it open.

## Not checked

- Any number, by either of us.
- Git history, by me. Astra's statement that `d0ed354` used model 8 is its check alone.
- The 216-cell figure for CACK, and the 1.33 and 153 far-cell figures.
- Whether Astra would accept the items in section 5: it has not seen them, and this is the only round.

Files read this round: 6 (Astra's review, three test files, two tools). Tool calls: 10 this round, 105 in all.
