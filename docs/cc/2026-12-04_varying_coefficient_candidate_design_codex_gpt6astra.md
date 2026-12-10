What this is: Astra's design for the varying-coefficient candidate, 4 December 2026. Who wrote it: Astra (OpenAI Codex, gpt-6-astra), read-only.

**Verdict.** Add the candidate through shared functions; preserve the saved CV experiment. The complete change exceeds the brief’s line estimate.

**Benefit.** Tests whether latitude-dependent cover effects improve prediction of unfamiliar cover mixtures without choosing a model for its hemlock sign.

**Design.**

1. In [R/model_registry.R](/home/expert/Documents/contracting/Andria/paleo-RF-wt/varcoef/R/model_registry.R:87), append `loc100_varying`:
   ```r
   ~ s(x,y,bs="gp",k=100) + s(elev,k=50) +
     s(y,by=ET,k=4) + s(y,by=ST,k=4)
   ```
   Append it last in `CV_MODELS`; append `157L`, `100L`, and `"varying"` to the three metadata vectors at lines 98–102. Preserve the original fifteen entries. Numeric-by smooths contain constant slopes: do not add ET/ST again. Scripts 4–6, configurations and fitter need no changes.

2. Add `cv_check_terms(saved_terms, models)` in `R/cross_validation.R`, comparing named saved terms with `calibration_terms()`. In `tools/cross_validate_albedo.R:78`, accept either the sixteen models or their original fifteen-entry prefix, with unchanged definitions/counts. At line 86, validate prediction-file terms, falling back to frozen terms for original files. At line 324, load existing predictions/summaries and fit only missing model IDs; retain failed fits. Save terms alongside the existing holdout hash. At line 392, use `CV_COEFFICIENTS`. Work on a copied run from `1d31cfc/.rundirs/cv2-holdouts`; preserve original records and **holdouts.rds bytes**. The candidate’s expected 157 coefficients remain below 748, preserving feasibility. No new CLI mode.

3. Move `tools/check_cv_separation.R:159–188` into `R/cv_separation.R` as `recovery_fits(cal, month, truth, settings, models)`, returning replicate, term and attempt tables. Both the existing tool and verification call it. Reuse `exchange_contrast(fit, exchange)` unchanged.

   At `generator_mean():165`, accept `"varying"` with `b=-0.5+0.25*z('y')`; retain all other generator terms. Freeze twenty named-seed responses per month from existing scales/endpoints. Fit the fixed trio `loc100_varying`, `loc100_linear`, `mod8`, independently of the winner. Also return each fixed-exchange cell’s link-prediction difference divided by 0.1, compared with exact slope `A*b/sd(ET)`. Report bias by cell without introducing a threshold. Keep `CV_RECOVERY_TRUTHS` and the original twelve-check rule unchanged.

   At `location_concurvity():227`, concatenate both by-smooth matrices for cover rank/count. Label them correctly; leave joint concurvity NA with an explicit two-smooth explanation.

**Hand check.** Two cells exchange `(ET,ST,OL)=(.4,.4,.2)` for `(.3,.5,.2)`. Starting logits zero and ST-minus-ET slopes +1/−1 give changes +0.024979/−0.024979. Weights ¼,¾ give −0.012490. Existing matrix arithmetic agrees; reversal negates the contrast and preserves SE.

**Verification.** One exact-commit `verify_change.R` spec runs five fitting batches sequentially: three directions × twelve candidate fits, then two months × sixty recovery fits: **156 research fits**, plus two existing toy fits; retries additional. One verification job, one active fit, below six.

Assert setup count 157; constant/varying-slope representation; zero/reversed exchanges; covariance; unchanged old seeds, predictions, scores and holdout hash; identical scoring rows; append-only fitting and zero fits on repetition; stale formulas/hashes rejected. Update thin-plate-only fixtures and capacity counts. Regional recovery alone cannot establish slope recovery; anchors cannot validate this method.

**Estimated lines.** New/replacement changes exclude moves.

| File | + / − | Moved |
|---|---:|---:|
| `R/model_registry.R` | 9/4 | 0 |
| `R/cross_validation.R` | 5/0 | 0 |
| `tools/cross_validate_albedo.R` | 27/7 | 0 |
| `R/cv_separation.R` | 32/4 | +30 |
| `tools/check_cv_separation.R` | 3/0 | −30 |
| `tests/test_model_registry.R` | 14/3 | 0 |
| `tests/test_cross_validation.R` | 3/2 | 0 |
| `tests/test_cross_validation_stages.R` | 24/1 | 0 |
| `tests/test_cv_separation.R` | 32/6 | 0 |
| New verification spec/report | 65/0; 40/0 | 0 |
| Brief/changelog entry | 8/0; 8/0 | 0 |
| Scientific/general questions | 4/0; 0/0 | 0 |
| This design report | 70/0 | 0 |

Total **+374/−57**, including moves.

**Questions and limits.** Confirm the revised cost and stipulated slope. If selected, approve a matching no-location comparator or explicitly revise recovery; meanwhile retain the configured model. Capacity, in-range and ordinary recovery remain outstanding. No factorial expansion or new scheduler.

Precedent: Hastie & Tibshirani (1993), *Varying-Coefficient Models*, **JRSS B 55:757–779**, supports smooth coefficients; latitude/amplitude are judgements ([DOI](https://doi.org/10.1111/j.2517-6161.1993.tb01939.x)). No execution or reference-checker validation.

Files read: requested brief/answer, rules, protocol, contract, questions, callers/helpers/tests, specs and saved records; tools: read-only shell, literature retrieval, two delegated design checks.