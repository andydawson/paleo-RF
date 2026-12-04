# Brief: firm up the cross-validation's handling of spatial autocorrelation (design, review, build)

Given on 3 December 2026. Astra (Codex, `science-reviewer` role copied in, ultra effort) designs; Fable
(`science-reviewer`) reviews adversarially; an Opus agent builds. Chris's rules on simplicity and architectural
additions apply.

**Benefit to the paper:** a reviewer must be able to see that the model choice is not an artefact of spatial
autocorrelation between withheld and training cells, and where the 250 km near/far cut comes from.

## What Chris asked (paraphrased)

He asked for a cross-validation that handles both unseen land-cover mixtures and spatial autocorrelation. He judges
that protocol 2 does the cover part properly but the spatial part looks tokenistic and must be solid for a reviewer.
Weak points put to him: (1) the 250 km cut that decides which withheld cells choose the model is a judgement, never
measured; (2) the choice is made on nearby withheld cells, the ones most likely to share errors with training
neighbours, which may favour location terms (the winner, loc100_linear, has one); (3) the far-cell check is thin
(lead 1.33 standard errors, about half from one western Alaska block); (4) the buffered design was designed and
reviewed but not built.

**He approved the cheap route first, using only saved predictions (no new fits):**
1. measure how far the model errors stay spatially correlated (a correlogram or equivalent);
2. re-score the saved withheld predictions at several near/far distances (for example 100, 250, 500 km and the
   measured range) and show whether the choice changes.
He will decide on building the buffered design after seeing this.

## Records to read first (do not take this summary as given)

- Protocol 2: `docs/cc/2026-11-06_cv_protocol_v2.md`; write-up draft `docs/cc/2026-11-29_cv_method_writeup_draft.md`.
- Spatial folds design, reviews and reconciliations: `docs/cc/2026-11-23_cv_spatial_folds_*`,
  `docs/cc/2026-11-24_cv_spatial_folds_*`, decisions `docs/cc/2026-11-26_cv_spatial_folds_decisions.md`.
  Note both reviewers agreed on 24 November that residual correlograms cannot certify independence and should not
  set the distance automatically (Telford and Birks 2009; Trachsel and Telford 2016; Roberts et al. 2017). Address
  this directly: what can a measured range honestly support, and what should it be measured on?
- Far-cell check: `tools/check_cv_far_cells.R` and `docs/cc/2026-11-26_cv_far_cells_check_*`.
- Code: `R/cross_validation.R` (cv_scoring_rows, cv_score), `R/cv_separation.R`, `tools/cross_validate_albedo.R`.
- Saved protocol 2 outputs (untracked; list and read CSV headers only):
  `/home/expert/Documents/contracting/Andria/paleo-RF-verify/1d31cfc/.rundirs/cv2-holdouts/output/cross_validation_v2/`
  (predictions_d*_*.rds, by_distance*.csv, validation_cells.csv, scores.csv, ...). Far-cell outputs:
  `/home/expert/Documents/contracting/Andria/paleo-RF-verify/b140008/.rundirs/cv-far-cells-4/far/`.

## Deliver (at most about 900 words)

1. Is Chris's "tokenistic" assessment fair? Two or three sentences, with evidence.
2. The design of the cheap check: exactly what is measured (on which residuals, which months, which distance
   bins), what is re-scored at which distances, and the output (one table and at most one figure). Reuse first:
   extend `tools/check_cv_far_cells.R` and the existing scoring functions rather than adding a parallel path.
   Line estimate, files touched.
3. Decision rule stated in advance: which results would say the choice is robust, and which would say the buffered
   design must be built. No new automatic gate in the code.
4. What a reviewer would still object to after the cheap check, honestly.
5. "Not worth doing".
