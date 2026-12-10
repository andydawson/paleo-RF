# Brief: one varying-coefficient candidate in the cross-validation grid

What this is: the design brief for one change. Written by the main Claude session, 4 December 2026.

## Benefit
Tests whether letting the cover effect change with latitude predicts past cover mixtures better than one
continental cover effect per month, the likely cause of the hemlock decline's wrong winter sign.

## Decisions on record (Chris, 4 December 2026)
- Approved: add one varying-coefficient candidate to the 15-model grid, as Astra recommended on 3 December
  (`2026-12-03_interaction_models_answer_codex_gpt6astra.md`): loc100_linear's location and elevation terms,
  with ET and ST replaced by `s(y, by = ET, k = 4) + s(y, by = ST, k = 4)`. Approved with its stated cost:
  about +140-200 / -10-20 lines (R/model_registry.R, R/cv_separation.R, tests, verification records), 36 extra
  cross-validation fits, and about 120 fits for a planted-truth (recovery) check with a known varying slope.
  It is scored by the current cross-validation (protocol 2); the buffered design comes later.
- Snow as a covariate: keep the 27 November decision, no snow covariate (snow enters only through the snowy
  and snow-free models and their weighting).
- Model-7-style Gaussian-process cover candidates: not now.

## Asked of the design (read the simplicity rules in ~/.claude/CLAUDE.md, quoted in the prompt)
- Reuse first: the registry (`R/model_registry.R`), the fitter, `R/cv_separation.R` (recovery and the
  cover-contrast diagnostics, which assume ET/ST coefficients or one cover smooth), `tools/cross_validate_albedo.R`
  (saved results cannot simply accept an appended candidate: lines 78-90), `CV_COEFFICIENTS`, `CV_LOCATION_K`,
  `CV_COVER_FORM` (built with rep() for a 5 x 3 grid).
- Shared, small functions where callers need the same thing (e.g. the summergreen-minus-evergreen contrast
  of a fit, whatever its cover form), not a special case per model inside each caller. No modes, options or
  registries beyond the one new registry entry.
- How the candidate's 36 fits join the saved protocol 2 results without refitting the other 540, or why
  they cannot.
- The planted-truth check with a known latitude-varying slope: the smallest addition to the existing recovery.
- Files, and +added / -removed lines per file (moved and new separately), code, tests, spec, docs; the
  fitting jobs and their size. Recommendations do not authorise additions beyond Chris's approval above.

## Decisions on the design, 4 December 2026 (Chris)
- Approved the lean design agreed in `2026-12-04_varying_coefficient_candidate_reconciliation_codex_gpt6astra.md`,
  including the fit stage keeping the 540 saved fits (on a copy of the protocol 2 run) and fitting only the 36 missing.
- Planted slope: Fable's sign-changing 0.5 z(latitude).
- If the candidate wins the cross-validation, a location-free comparator for ordinary recovery is decided then; nothing built now.

## Decisions after the code reviews, 10 December 2026 (Chris)
- Fable's lean test fixes (zero-line count checks; net -4), not the extra selection fixture and fake-fitter test.
- The overrun is accepted: code and tests about +85/-32, spec about +85.
