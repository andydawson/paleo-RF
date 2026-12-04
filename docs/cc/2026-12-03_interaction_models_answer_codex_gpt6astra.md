# Astra, 3 December 2026 (gpt-6-astra, ultra effort, read-only)

**What this is:** Astra's answer to Chris's question (interact).

**Verdict.** Yes: one small varying-coefficient GAM is sensible to test. Interactions could improve the hindcast, but cannot resolve cover–place confounding by themselves.

**Benefit.** This tests whether imposing one continental cover response distorts albedo changes when past cover changes at fixed places.

**Hand check.** Two ice-free cells change `(ET,ST,OL)` from `(0.4,0.4,0.2)` to `(0.3,0.5,0.2)`. Fractions remain valid. Starting from albedo 0.5, local ST-minus-ET coefficients of +1 and −1 give logits +0.1 and −0.1: albedos 0.524979 and 0.475021. With a hypothetical kernel −1 W m⁻² per 0.01 albedo, forcing is −2.4979 and +2.4979 W m⁻². Areas 1:3 give regional mean +1.249 W m⁻². `R/cv_separation.R:109–119` and `scripts/8_radiative.R:111` support this arithmetic. The current linear model cannot give opposite signs for that identical exchange within one month.

**Findings.**

- **Should-fix, framing — `R/model_registry.R:31,80–102`.** Monthly fits already allow seasonal differences; smooth cover surfaces already allow nonlinear composition effects. What is absent is cover interacting with place or elevation. Model-7-style GP cover alone would not supply that. Correcting the description adds no code.
- **Should-fix before implementation — `R/cv_separation.R:192–195,227–260`.** Recovery assumes a matching model without location; diagnostics assume either ET/ST coefficients or one cover smooth. A new formula alone would break these assumptions. Reuse the existing full-model contrast calculation; verify the new candidate through these callers. Necessary adaptations add lines, included below.

Approximately 2,800 cells per month support a restrained comparison, but spatial correlation and sparse local cover variation reduce the information available. Interactions give cover and place **more freedom to substitute for each other**. They may reduce misspecification while increasing concurvity and uncertainty. Buffered CV tests transfer with nearby training removed; it cannot observe a cover intervention at a fixed place or establish causal attribution.

**Options compared.**

| Option | Learning, extrapolation and practical fit |
|---|---|
| Varying-coefficient GAM | `s(y,by=ET)` and `s(y,by=ST)` learn latitude-dependent slopes; elevation can replace latitude. Coarse `s(x,y,by=...)` surfaces allow regional variation. Slopes remain interpretable and linear in cover on the logit scale beyond modern cover support. Geographic extrapolation remains assumption-dependent. Uses existing fitting, prediction and uncertainty machinery; modest additional fit complexity. |
| Tensor GAM | `te(y,ET)` allows both the cover curve and its latitude dependence to change. More flexible, harder to interpret and costlier; extrapolation follows the chosen spline basis. Composition and main-effect accounting need care. |
| Snow interaction | Snowy share can modify cover slopes, but retrieval share depends on canopy detection and is not an independent snow measurement. Requires predictor preparation and a hindcast snow assumption. The planned response-scale mixture `(1−s)α_free+sα_snow` already permits snow-dependent cover contrasts. Separate panels have less support; their extrapolation inherits their fitted models. |
| Trees / neural networks | Learn nonlinearities and interactions automatically. Ordinary constant-leaf trees plateau beyond predictor split ranges—not necessarily immediately outside the joint cover hull. Neural extrapolation is uncontrolled. Interpretation is weaker; tuning multiplies fits. Both require new fitting and uncertainty paths. |

**Recommendation.** Propose one candidate retaining `loc100_linear`’s location/elevation terms and replacing ET/ST with `s(y,by=ET,k=4)+s(y,by=ST,k=4)`. Numeric-by smooths include constant slopes; do not duplicate ET/ST. Expected setup count: 157 versus 151, requiring verification. Latitude and `k=4` are project judgements; this tests a broad gradient, not every regional difference.

Budget **+140–200/−10–20 = net +120–190 lines**, including registry metadata, recovery/diagnostic adaptations, focused tests, verification and records. No new fitter. Incremental CV load: **36 fits**, or **up to 144 buffered**; full grids become 576 or 2,304. Existing saved results cannot simply accept appended candidates (`tools/cross_validate_albedo.R:78–90`). One additional recovery truth across three models, two months and twenty replicates adds 120 fits.

**Published precedent.**

- Hastie & Tibshirani (1993), *Varying-Coefficient Models*, **JRSS B** 55:757–779, supports smooth coefficient functions. [DOI:10.1111/j.2517-6161.1993.tb01939.x](https://doi.org/10.1111/j.2517-6161.1993.tb01939.x).
- Bright & Astrup (2019), *Combining MODIS and National Land Resource Products to Model Land Cover-Dependent Surface Albedo for Norway*, **Remote Sensing** 11:871, equations 2–5 support snow/environment-dependent cover albedo. [DOI:10.3390/rs11070871](https://doi.org/10.3390/rs11070871).
- Paciorek (2010), *The Importance of Scale for Spatial-Confounding Bias and Precision of Spatial Regression Estimators*, **Statistical Science** 25:107–125, supports examining relative spatial scales; applying its warning here is an inference. [DOI:10.1214/10-STS326](https://doi.org/10.1214/10-STS326).
- Ben Aba, Sylvain, Drolet, Nadeau & Anctil (2026), *Disturbance history and canopy structure drive growing season albedo dynamics in boreal forests*, **IJAEOG** 146:105108, provides random-forest albedo precedent, not palaeo extrapolation validation. [DOI:10.1016/j.jag.2026.105108](https://doi.org/10.1016/j.jag.2026.105108).

**What the proposed verification misses.** Existing recovery truths have constant cover slopes (`R/cv_separation.R:165–172`). Add a known varying-slope case, alongside zero-change, exchange-reversal and constant-slope reduction checks. Named seeds preserve existing recovery draws; the pipeline retains 100 draws. Seed-1 identity and historical tolerances establish preservation, not interaction validity.

**Questions for Chris or Andria.** Approve this single candidate or retain the grid? Retain the 27 November no-snow-covariate decision, or reopen it? Meanwhile code uses all-days `loc100_linear`. Today’s buffered-CV wording supersedes the recorded deferral only if intended; counts above are conditional.

**Not worth doing.** A full interaction factorial, neural networks now, another contrast framework, or selecting models to obtain the desired hemlock sign.

**Not checked.** No execution; hemlock values and equal-area support across its three steps remain unverified. No reference-checker run; ML methods beyond the abstract unread.

Files read: rules/README, supplied records, configurations, relevant scripts/helpers/tests, both scratch scripts and permitted CSVs; tools: read-only shell, published-literature web retrieval and two delegated checks; no writes or R execution.