# Brief: should interaction models join the cross-validation grid?

Given on 3 December 2026 by Chris. Astra (Codex, science-reviewer role, ultra effort) advises; nothing is built from
this brief. Chris's simplicity rules apply.

**Benefit to the paper:** the hindcast changes cover at fixed places; if the true cover effect differs by region,
season and snow regime, an additive model may get the forcing wrong (today's northeast winter sign is an example).

## Chris's question (paraphrased)

All 15 candidates (`R/model_registry.R`, CV_MODELS) are additive on the logit scale: location + elevation + cover,
with one cover effect for the whole continent each month. Would it make sense to add interaction models to the grid,
so the cover effect can differ by place, elevation or snow regime? He is open on the form: varying-coefficient GAMs
(e.g. `s(x, y, by = ET)`, `te(lat, ET)`), or machine-learning models such as gradient-boosted trees (XGBoost) or
neural networks that capture non-linearities and interactions. The broader question: is it sensible, and what would
it mean for the key open issue that the current models struggle to separate the effect of location from that of
land cover, which the buffered cross-validation (now to be built) is meant to address?

## Context to read

- Today's records on the same branch: `2026-12-03_cover_vs_place_question_brief.md`, Astra's answer
  `2026-12-03_cover_vs_place_answer_codex_gpt6astra.md`, Fable's review `2026-12-03_cover_vs_place_review_fable.md`.
- Today's quick hemlock result (scratch scripts named in the prompt): the chosen loc100_linear gives summer cooling
  but winter warming in the northeast over 6 to 4.5 ka; its continental summergreen-minus-evergreen coefficient is
  negative in November to January.
- Cross-validation: `docs/cc/2026-11-06_cv_protocol_v2.md`, `docs/cc/2026-11-29_cv_method_writeup_draft.md`,
  `docs/cc/2026-11-26_cv_spatial_folds_decisions.md` (buffered design to be built), `docs/cc/questions_for_andria_scientific*.md`
  (section 8 questions on cover effects depending on snow), the memory note that a GP-cover (model 7 style) form was
  also suggested today.
- Project rules: readability for Andria (R users), keep the pipeline simple, published precedent from this domain.

## Deliver (at most about 900 words, plain language)

1. Is adding interactions sensible here, and why or why not, given the data (about 2,800 1-degree cells per month,
   cover fractions, strong cover-latitude-snow correlation) and the task (extrapolating to past cover mixtures).
2. The options compared: varying-coefficient GAMs (which forms), snow-regime interactions (e.g. by snowy share), and
   tree/neural models; for each, what it can learn, extrapolation behaviour outside the modern cover range (trees are
   flat beyond the data), interpretability, fit cost, and fit with the existing pipeline.
3. The key issue: does adding interactions make the cover-versus-place separation better, worse, or just different
   (more freedom to trade cover for place; identifiability; concurvity), and how the buffered cross-validation and
   the snowy/snow-free models interact with that choice.
4. Published precedent (albedo / land cover / spatial modelling; varying-coefficient and ML in this domain).
5. A recommendation: the smallest sensible addition, if any, with line and fit-count estimates; "Not worth doing".
