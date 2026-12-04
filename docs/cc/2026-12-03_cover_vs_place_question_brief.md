# Brief: can we tell how much a fitted model relies on cover versus place, and whether that split is right?

Given on 3 December 2026 by Chris. Astra (Codex, science-reviewer role, ultra effort) answers first; Fable reviews;
Chris decides what, if anything, is built. Chris's simplicity rules apply. Advice and a proposal only: nothing is
built from this brief.

**Benefit to the paper:** the hindcast holds place fixed and changes cover, so the forcing is only right if the model
attributes albedo differences to cover where cover is the cause. A reviewer will ask how we know the location term has
not absorbed the cover effect.

## Chris's question (paraphrased)

For a fitted calibration model (location smooth + elevation smooth + cover term; the 15 cross-validation candidates in
`R/model_registry.R`, e.g. loc100_linear, the default since 29 November, and Andria's model 8):
1. Can we see what the location term has learned (e.g. map the Gaussian-process smooth)?
2. Can we measure how much the model depends on cover and how much on location?
3. Can we judge whether that split is valid: if a model leans too much on location, can we demonstrate that it should
   have learned more from cover (and the reverse)? Chris is not sure the question is well posed; help pose it properly.

## Context to read (do not take this summary as given)

- Models and fitting: `R/model_registry.R`, `scripts/4_*` (calibration), `config.R`; the hindcast path `scripts/5_*`,
  `scripts/6_*`, `scripts/7*`.
- Cross-validation: `docs/cc/2026-11-06_cv_protocol_v2.md`, `docs/cc/2026-11-29_cv_method_writeup_draft.md`,
  `docs/cc/2026-11-26_cv_spatial_folds_decisions.md` (buffered design now to be built).
- Existing evidence on this exact question: the separation / planted-effect checks, `R/cv_separation.R`,
  `tools/check_cv_separation.R` and their records under `docs/cc/` (search "separation", "planted", "recovery",
  "capacity"); saved outputs (CSV only):
  `/home/expert/Documents/contracting/Andria/paleo-RF-verify/1d31cfc/.rundirs/cv2-holdouts/output/cross_validation_v2/separation/`
  (e.g. passed.csv, capacity.csv). A reviewer noted: in the northeast in April the evergreen-to-summergreen albedo
  contrast with linear cover is -0.045, -0.024, -0.009, -0.002, -0.036 at location 0, 12, 30, 100 (chosen), 500,
  while planted cover effects were recovered by the chosen model in 12 of 12 checks against 5 of 12 without location.
- Records of earlier thinking: `docs/cc/2026-11-10_cv_protocol_v2_results_review_fable.md` and the memory that cover
  contrasts are exploration only; `docs/cc/questions_for_andria_scientific.md`.

## Deliver (at most about 1,200 words)

1. The question posed properly: what "relies on cover vs place" can mean for a GAM with correlated predictors
   (concurvity between the location smooth and cover), and what is identifiable from observational data at all.
2. Diagnostics, cheapest first, each with: what it shows, what it cannot show, published precedent (statistics and,
   above all, this domain: albedo, land cover, spatial confounding in GAMs/regression, e.g. Hodges & Reich 2010,
   Dupont et al. 2022 spatial+, mgcv concurvity), cost (saved fits vs new fits), and line estimate. Include at least:
   mapping the fitted location term; mgcv concurvity; variance/term contributions; the cover contrast as location
   flexibility varies; the planted-effect checks already built; spatial+ or similar deconfounding; comparison with
   independent published cover-albedo contrasts (e.g. Gao et al., Bright, Duveiller et al. 2018 is already in data/).
3. On validity: which evidence could actually show a model leans too much on location (or too little), and how it
   relates to the buffered cross-validation now to be built.
4. A recommended minimal set for Chris, and "Not worth doing".
