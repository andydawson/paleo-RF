# Brief: a short slide deck explaining the cross-validation (design, review, build)

Given on 3 December 2026, for Chris's meeting with Andria this afternoon. Astra (Codex, science-reviewer role, ultra
effort) designs the content; Fable (science-reviewer) reviews; the main session builds it as a slide deck (16:9 HTML
slides, downloadable as PDF/pptx). No reconciliation round (Chris chose speed). Chris's simplicity rules apply.

**Benefit:** Andria understands quickly how the current cross-validation chose the model, and why a buffered design
is needed to show the model learns the cover effect rather than remembering the place.

## Chris's request (paraphrased)

Recreate the CV graphic as a didactic explainer, about two pages/slides (three at most):
1. **The current approach**, with the plain steps beside or inside the pictures: Goal; Step 1 use the past cover
   mixtures to find the directions in which the past leaves today's range; Step 2 hold back the 20% of modern cells
   furthest along each direction and fit on the rest; Step 3 score predictions on held-back cells, weighted by how
   much of the past lies in each direction and month (only cells under 250 km from training choose); Step 4 choose
   the simplest model within one standard error of the best (standard errors from resampling 5-degree blocks).
   Present it neutrally; a short boxed note says the choice on nearby cells is under review (see next slide).
   Real data where it helps: the existing figure `figures/diagnostics/cv_sampling.png` (panels: April map of
   held-back near/far cells; cover triangle with one holdout direction; gap from the best in standard errors) can be
   reused whole or by panel; say if it must be redrawn (e.g. show all three holdout directions in the triangle; Chris
   noticed only one direction was shown and asked why the held-back cells all sat on one side).
2. **The problem and the fix, schematic (not real data):** nearby training cells share both a held-back cell's place
   and similar cover, so the nearby score cannot tell a model that learnt how albedo responds to cover from one that
   remembers the region (location term). In the hindcast the place stays fixed and the cover changes, so a model that
   put the cover effect into its location term would understate albedo change from cover change, i.e. the forcing.
   Then the buffered design: remove training cells within a buffer distance of the held-back cells, refit, score;
   how it differs from now and how it fixes the problem; its cost (refits) and the open choice of the distance
   (to be informed, not set, by a correlogram of errors).
   Facts to keep: 93.9% of the hindcast's outside-range target is at cells fitted that month (99.5% Mar-Sep,
   77-81% Nov-Jan); far-cell check (>= 250 km) keeps loc100_linear but narrowly (1.33-1.56 SE over the simpler
   location models; 48% of the margin over loc100_tp50 from one western-Alaska block).

## Records
`docs/cc/2026-11-29_cv_method_writeup_draft.md`, `docs/cc/2026-11-06_cv_protocol_v2.md`,
`docs/cc/2026-11-26_cv_spatial_folds_decisions.md`, `docs/cc/2026-11-2[34]_cv_spatial_folds_design_*`,
`docs/cc/2026-12-03_cv_diagram_*`, `tools/plotting/plot_cv_sampling.R`.

## Deliver (at most about 700 words)
For each slide: title (a plain sentence), the exact on-slide text (short), and the picture: for real-data panels,
which existing panel or what to redraw; for schematics, a precise description an implementer can draw in SVG (shapes,
labels, colours by role). Then: what the slides must not claim; "Not worth doing".
