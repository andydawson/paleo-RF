# CV explainer deck: design by Astra

**What this is:** the slide content and pictures for the two-slide CV explainer, answering `2026-12-03_cv_explainer_deck_brief.md`.
**Who wrote it:** Astra (OpenAI Codex, gpt-6-astra, ultra effort, read-only), 3 December 2026.

**Verdict.** Use two 16:9 slides; redraw the triangles and reuse the April map.

**Benefit.** Andria can understand how CV chose the model and why removing nearby training cells would test its reliance on geography.

**Slide 1 title: “The current test withholds unfamiliar cover mixtures to choose the model.”**

**Exact on-slide text:**

> **Goal:** Predict albedo for past cover mixtures beyond today’s range.
>
> **1. Find directions.** Use past mixtures to identify three directions leaving today’s cover range.
>
> **2. Withhold and fit.** Separately withhold the furthest 20% of modern cells along each direction. Fit each candidate to the remainder, month by month.
>
> **3. Score predictions.** Average squared errors by month, departure direction and distance beyond the cover range; weight toward the past’s outside-range mixtures. Only held-back cells **<250 km from training** can choose the model.
>
> **4. Choose.** Take the fewest coefficients within one paired standard error of the best. Estimate these errors with 1,000 resamples of 5° geographic blocks.
>
> **Chosen: loc100_linear.** Best score; no other candidate within one SE.
>
> **Under review:** choosing on nearby cells — see next slide.

**Picture.** Left 60%: three small **real-data April triangles**, above the existing April map, panel a. Right 40%: the four steps and result.

Redraw panel b separately for d1, d2 and d3 using saved memberships and directions. Label corners open land, summergreen and evergreen. Show the full modern hull dashed and remaining training hull solid. Black arrows indicate:

- Less evergreen, more summergreen.
- Less open land, more summergreen.
- Less summergreen, more open land.

Use grey training cells, orange held-back cells <250 km, purple held-back cells ≥250 km. Shared legend; connect the second triangle to the map labelled “April, direction 2”. The tails are separate, potentially overlapping holdouts. The original triangle showed only direction 2, explaining its one-sided appearance. Omit the crowded fifteen-model chart.

**Slide 2 title: “Removing nearby training cells tests reliance on neighbours.”**

**Exact on-slide text:**

> **The concern:** Nearby cells share geography and similar cover. Predicting them well does not isolate the cover response.
>
> **The hindcast:** Place stays fixed; cover changes. If location absorbs a genuine cover response, predicted albedo change—and its forcing—can be too small.
>
> **Proposed test:** Keep the cover exclusions. Test geographic groups in turn; remove training cells within distance **h** of tested cells → **refit → score**.
>
> This removes nearby training help; it does not prove the historical cover effect.
>
> **Cost:** Up to 2,160 main fits in the recorded four-group design, versus 540 now.
>
> **Distance h remains open:** an error correlogram informs the judgement.
>
> **Why place matters:** 93.9% of the weighted outside-range target is at cells fitted that month: 99.5% March–September; 77–81% November–January.
>
> **Existing far check, ≥250 km:** still chooses loc100_linear. Simpler location models trail by only 1.33–1.56 SE; one western-Alaska block supplies 48% of its squared-error advantage over loc100_tp50. No refits.

**Picture.** Label prominently **“Schematic—not observations.”** Draw matching “Current” and “Buffered” rectangles containing identical orange test dots and grey training dots. In “Buffered”, draw translucent blue circles of radius h around test dots; cross out grey dots inside their union. Orange dots remain tested; crossed-out dots are excluded, never scored. Retain grey dots outside. Beneath, repeat one location pin with different cover icons: “Same place; changed cover”. Put the factual statistics in a bottom strip.

**Hand check, off slide.** The saved runner-up’s excess MSE divided by its paired SE is 0.000177589 ÷ 0.000142982 = **1.24**: outside the one-SE threshold.

**Must not claim.** Current folds are spatially blocked; block resampling removes neighbour assistance; buffering guarantees independence or causal identification; current forcing is demonstrably understated; location cancels exactly on the albedo scale; far rescoring equals buffered refitting.

**Question for Chris.** Retain the earlier 250 km judgement or choose another h? The December brief reopens this; current code has no buffer.

**Not worth doing.** A third slide, twelve maps, fresh fits or bootstraps, interactive controls, or another plotting framework.

**Not checked.** No execution, export inspection or literature re-verification.

Files read: project rules/README, CV briefs/protocol/design/decisions/write-up, regression contract, question files, CV code/tests/configuration, saved CSVs and PNG; team tools: 54 read-only shell calls, one image view, two factual subagents.