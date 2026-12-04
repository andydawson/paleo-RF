What this is: Astra's reconciliation of its varying-coefficient design with Fable's review, 4 December 2026 (one round). Who wrote it: Astra (OpenAI Codex, gpt-6-astra), read-only.

**Verdict.** Accept the reductions; planted truth and ordinary recovery for a new winner remain unresolved.

**Benefit.** Tests whether latitude-dependent cover effects improve prediction of withheld mixtures.

**Hand check.** Coefficients: 1+99+49+4+4=157. With A=1, sd(ET)=0.1 and z(y)=−1,0, a 0.1 evergreen gain gives logit changes −0.75,−0.5. Fable’s fixture gives albedo changes −0.0251,−0.1047; weights ¼,¾ give −0.0848.

**Reconciliation.**

1. **Cut 1—AGREE.** Delete term stamping. Existing formula/input checks suffice for this copied experiment (`tools/cross_validate_albedo.R:74–90`).
2. **Cut 2—AGREE.** Keep recovery inline. Accept `varying` through the existing command; generate each named-seed response once before its three fits. Verification must call `recovery_statistics()`: the existing summarizer excludes this truth (`tools/check_cv_separation.R:212`).
3. **Cut 3—AGREE.** Keep capacity metadata at fifteen; index their names, including all three test callers. Otherwise logical indexing recycles (`R/cv_separation.R:194`). A varying winner still lacks ordinary recovery’s comparator.
4. **Cut 4—AGREE** to deleting the table. Regional recovery cannot establish local slopes: cell biases +3ε,−ε cancel under weights ¼,¾. Fable’s noise estimate is unchecked.
5. **Far-cell fix—AGREE.** Use current coefficient counts at `tools/check_cv_far_cells.R:47`; test comparable 157 against 198. Copy to `.rundirs/cv2-holdouts`: saved `inputs.csv` confirms relative paths.
6. **Essential tests—AGREE** on 157, missing-only fitting, planted arithmetic and one baseline refit. **DISAGREE** with merged `scores.csv` byte identity: best-relative fields can change (`R/cross_validation.R:356–368`). Preserve original files and old predictions/numerical scores; assert zero fits on repetition.
7. **“Not shown”—AGREE.** Script 6:45 extrapolates latitude; candidate null recovery is absent; record addition after seeing results. Chris must choose a matching comparator or revised ordinary recovery before claiming its completion.
8. **Question 1—UNRESOLVED.** Chris: −0.5+0.25z(y), or sign-changing 0.5z(y)? Both remain negative in the northeast; neither is implemented. Estimated linear-model bias cannot decide.
9. **Question 2—DISAGREE** that scoped append needs renewed approval: the brief explicitly requests joining 36 fits to 540. Neither 576 refits nor another folder argument is necessary.
10. **Line counts—AGREE** only with scope stated: +147/−26 excludes +20 documentation.

**Agreed design.**

- Append `loc100_varying`: location k=100, elevation k=50, two numeric-by latitude smooths k=4; coefficient count 157.
- Reuse copied holdouts, predictions, fitter and contrast calculation.
- Fixed recovery trio: candidate, `loc100_linear`, `mod8`; retain the original twelve-check rule.

**Jobs.** Exact-commit verification: 3×12 CV fits, 2×60 recovery fits, one baseline refit; sequential. Existing toy fits/retries additional.

**Final estimates; no moves.**

| File | +/− |
|---|---:|
| R/model_registry.R | 9/5 |
| R/cv_separation.R | 5/3 |
| tools/cross_validate_albedo.R | 15/7 |
| tools/check_cv_far_cells.R | 1/1 |
| tools/check_cv_separation.R | 11/5 |
| tests/test_model_registry.R | 3/3 |
| tests/test_cross_validation_stages.R | 12/0 |
| tests/test_cv_separation.R | 10/2 |
| Verification spec; generated report | 49/0; 40/0 |
| Brief; changelog; scientific questions | 8/0; 8/0; 4/0 |
| This reconciliation | 50/0 |

Total **+225/−26**; implementation and records excluding this report **+175/−26**.

**Not worth doing.** Duplicate exchange/covariance tests.

**Not checked.** Execution, reference verification, new-method performance.

Files read: packet, rules, overview, contract/questions, configuration, callers/helpers/tests, saved generator/endpoints/input records; tools: read-only shell, word-count calculation and one delegated audit.