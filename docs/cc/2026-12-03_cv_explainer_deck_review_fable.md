# CV explainer deck: Fable's review of Astra's design

**What this is:** quick review of `2026-12-03_cv_explainer_deck_design_codex_gpt6astra.md` (no reconciliation round, by Chris's choice for speed).
**Who wrote it:** Fable (Claude, science-reviewer role, read-only), 3 December 2026.

**Verdict.** Slide 1 passes with plainer words. Slide 2's schematic and two lines need correcting. No slide number is wrong. Fixes add nothing; finding 4 could add one line.

**Benefit.** Andria sees how the model was chosen and what a buffered test adds.

**Hand check.** From the saved CSVs: 0.0001776/0.0001430 = 1.24; 1.33–1.56; 0.12031/0.12816 = 93.9%; 99.5%; 76.6–81.1%; 0.4805; 540; 2,160. All agree.

**Cut.** "paired", "main" (the record adds up to 576 follow-up fits), the statistics strip.

**Findings (should-fix)**

1. **Schematic.** Circles round every test dot draw one ring round all held-back cells, rejected on 24 November. The design tests one of four groups per direction each round; the rest stay held back, unscored. Also hidden: now only cells under 250 km from training score; buffered, the whole group scores, none within the buffer of training. "Never scored" is wrong: directions overlap. Draw "Buffered, round 1 of 4": one patch scored, its crossed ring "left out this round", other patches hollow.
2. **93.9%.** Under "Why place matters" it reads as support for the buffer; the write-up uses it to argue the buffered test is harder than the hindcast.
3. **Far check.** 1.33–1.56 is four simpler models; 48% is the lead over the more complex runner-up. One cell (Unimak Island) supplies 14–29% of those four deficits.
4. **Omission.** Saved outputs (`/home/expert/Documents/contracting/Andria/paleo-RF-verify/1d31cfc/.rundirs/cv2-holdouts/output/cross_validation_v2/separation/passed.csv`, `/home/expert/Documents/contracting/Andria/paleo-RF-verify/1d31cfc/.rundirs/cv2-holdouts/output/cross_validation_v2/separation/capacity.csv`) bear on the concern. Planted cover effects: recovered by the chosen model (12 of 12 checks), not without a location term (5 of 12). Real northeast April evergreen–summergreen contrast, linear cover: −0.045, −0.024, −0.009, −0.002, −0.036 at location 0, 12, 30, 100 (chosen), 500.

**Slide 1**
- Step 2, add: "(15 models, 540 fits)".
- 3: "Score squared error on held-back cells, weighted by how much of the past lies in each direction and month. Only cells under 250 km from training count."
- 4: "Choose the simplest model within one standard error of the best (standard errors from resampling 5-degree blocks)."
- "Chosen: location term (100), linear cover. Next best: 1.2 standard errors behind."
- Triangle titles: add 47%, 45%, 7%; write "range", not "hull".

**Slide 2**
- "Concern: A held-back cell's neighbours stay in training, sharing its place and similar cover. The score cannot tell learning the cover effect from remembering the region."
- "Buffered test: Same held-back cells, in four geographic groups per direction. For each group in turn: also remove training cells within the buffer distance, refit, score the whole group."
- "It shows whether the choice survives without neighbours, not that the cover effect is right: a coarser location term may win only because it carries across gaps better."
- "Cost: up to 2,160 fits (3 × 4 × 12 × 15) against 540, each on less data."
- "Buffer distance: still to choose. 100 km is too small: the next cell north is 111 km away. A plot of how alike nearby errors are will inform it."
- "93.9% of the past's outside-range cover is at cells fitted that month (99.5% March–September; 77–81% November–January), so this test is harder than the hindcast's task."
- "Existing check, no new fits (cells 250 km or more from training): same model, narrowly. Simpler models with a location term trail by 1.3–1.6 standard errors; one western-Alaska block gives 48% of the lead over the runner-up."

**Questions for Chris.** (1) Does the buffered score choose the model or sit beside the current choice? The 29 November record still says no buffer is built. (2) Show finding 4 to Andria?

**Not worth doing.** A third slide; new fits or plots.

**Not checked.** The deck, `/home/expert/Documents/contracting/Andria/paleo-RF-verify/1d31cfc/.rundirs/cv2-holdouts/output/cross_validation_v2/directions.pdf`, literature, this morning's 500 km finding.

Files read: 25; tool calls: 43.
