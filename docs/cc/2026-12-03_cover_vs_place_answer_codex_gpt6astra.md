# Cover versus place: Astra's answer

**What this is:** the answer to `2026-12-03_cover_vs_place_question_brief.md`.
**Who wrote it:** Astra (OpenAI Codex, gpt-6-astra, ultra effort, read-only, web for literature), 3 December 2026.

**Verdict.** We can describe the fitted allocation and test its sensitivity; we cannot infer a uniquely correct causal split. The existing linear-cover concurvity diagnostic needs correction before interpretation.

**Benefit.** This establishes how strongly the hindcast’s cover-driven albedo changes depend on spatial modelling assumptions, and what evidence supports their physical interpretation.

**The question posed properly.**

For each month, the model is
\[
\operatorname{logit}(\mu)=\beta_0+S(\text{place})+E(\text{elevation})+C(\text{cover}).
\]
“Relies on” has three meanings:

- **Fitted contribution:** how much each term varies across specified cells.
- **Replacement response:** predicted albedo change when cover changes at fixed place and elevation.
- **Causal attribution:** whether that replacement response represents a real cover effect.

The first two are calculable. The third requires assumptions and external evidence. Spatially patterned cover can compete with the location smooth—concurvity—and penalties select an allocation without establishing its causal correctness. Adding location can increase or decrease coefficient bias: Hodges & Reich (2010), *Adding Spatially-Correlated Errors Can Mess Up the Fixed Effect You Love*, **The American Statistician** 64:325–334, [doi:10.1198/tast.2010.10052](https://doi.org/10.1198/tast.2010.10052).

**Hand check.**

Take two ice-free cells, one month, two slices. Both change `(ET,ST,OL)` from `(0.6,0.3,0.1)` to `(0.5,0.4,0.1)`. With \(\beta_{ST}-\beta_{ET}=1\), each logit increases by 0.1. Starting logits −2 and −1 give:

| Cell | Older albedo | Younger albedo | Difference |
|---|---:|---:|---:|
| A | 0.119203 | 0.130108 | +0.010906 |
| B | 0.268941 | 0.289050 | +0.020109 |

Areas 1:3 give \(0.25(0.010906)+0.75(0.020109)=0.017808\). A hypothetical kernel −1 W m⁻² per 0.01 albedo gives −1.7808 W m⁻²: cooling.

This agrees with `R/cv_separation.R:109–119` and `scripts/8_radiative.R:99–105`. Place cancels on the **logit** scale but still affects response-scale contrast through baseline albedo. Thus location’s contribution cannot simply be subtracted from an albedo change.

**Findings.**

1. **Should-fix — `R/cv_separation.R:258–260`: the near-zero linear-cover concurvities are misleading.** Published mgcv 1.9-4 code prepends `1` to smooth-start indices before calculating the parametric endpoint. Starts `(4,103)` become `(1,4,103)`; the endpoint becomes zero. Index `1:0` consequently selects only the intercept, omitting ET/ST. Centred smooths then produce near-zero overlap. This matches `capacity.csv`, but does not demonstrate cover–place separation. Confirm the installed implementation, then correct or withhold these entries. Verification needs deliberately overlapping cover/spatial columns; the existing test at `tests/test_cv_separation.R:198–206` merely compares against the same package calculation. Estimated correction/check/documentation cost below. [Version-specific source](https://github.com/cran/mgcv/blob/1.9-4/R/mgcv.r#L3182).

2. **Should-fix — brief:25,47: buffered CV’s status conflicts with the decision record.** `2026-11-26_cv_spatial_folds_decisions.md:30` says “not built now.” Confirm whether this was reopened; otherwise replace the brief’s two statements, approximately **+2/−2 lines**. This prevents proposing work against a superseded premise.

**Diagnostics, cheapest first.**

Estimates below are additional code, focused checks and notes; none is authorization to build.

| Diagnostic | What it shows—and cannot show | Cost and precedent |
|---|---|---|
| **Reuse capacity contrasts** | April’s linear historical exchange is −0.045, −0.024, −0.009, −0.002, −0.036 across location sizes. Sensitivity is substantial and nonmonotonic; it does not identify which allocation is right. Report EDF alongside basis size. | Existing CSVs; **0 lines**. Hodges–Reich supports investigating coefficient changes; the project’s grid is a judgement. |
| **Reuse planted-effect checks** | Winner **12/12**, model 8 **12/12**, no-location **5/12**. These distinguish capability under stipulated truths, not real-world correctness. All generators contain geography and linear cover; neither passing model is thereby preferred. | Existing CSVs; **0 lines**. Morris, White & Crowther (2019), *Using simulation studies to evaluate statistical methods*, **Statistics in Medicine** 38:2074–2102, [doi:10.1002/sim.8086](https://doi.org/10.1002/sim.8086). |
| **Reuse published-contrast comparison** | Compare matched transitions, seasons, snow conditions and cells. Agreement supports physical plausibility; disagreement does not uniquely implicate location. The existing `explore_cover_contrasts.R` already implements the Duveiller comparison. | Saved exploration fits; **0 lines**. Domain precedents below. |
| **Map the location term** | Map `predict(type="terms")`’s centred `s(x,y)` contribution, with fitting support. This shows geographic structure, not a measured snow field or standalone albedo. | Saved selected/model-8 fits; **+35–50/−0**. [Wood’s mgcv prediction documentation](https://stat.ethz.ch/R-manual/R-devel/library/mgcv/html/predict.gam.html). |
| **Term contributions** | Summarise cover, place and elevation on identical rows using explicit weights. Report variances **and covariances**: \(\mathrm{Var}(\eta)=\sum\mathrm{Var}(T)+2\sum\mathrm{Cov}(T_i,T_j)\). Separate variances are not additive percentages. | Same saved fits; **+15–25/−0**. Same additive-predictor basis; weighting is a reporting judgement. |
| **Concurvity** | After correcting the parametric-block calculation, assess overlap rather than “percentage reliance.” Retain unavailable entries for the rank-deficient three-fraction smooths. High overlap warns of allocation sensitivity; low overlap cannot prove causal validity. | Saved fits; focused correction **+45–65/−5**. [Wood’s concurvity definition](https://stat.ethz.ch/R-manual/R-devel/library/mgcv/html/concurvity.html). |
| **Spatial+ sensitivity** | Estimate effects from cover variation remaining after spatial adjustment. It addresses smoothing-induced confounding under assumptions; it cannot manufacture independent cover variation. | New covariate and beta-response fits; linear-cover pilot roughly **+150–250/−0**. Dupont, Wood & Augustin (2022), *Spatial+: A novel approach to spatial confounding*, **Biometrics** 78:1279–1290, [doi:10.1111/biom.13656](https://doi.org/10.1111/biom.13656). Non-Gaussian weighting and prediction transformations require explicit treatment. |

For nonlinear cover, residualising raw fractions and fitting another smooth is insufficient: the published extension residualises **basis columns**. Dupont & Augustin (2024), *Spatial Confounding and Spatial+ for Nonlinear Covariate Effects*, **JABES** 29:455–470, [doi:10.1007/s13253-023-00586-7](https://doi.org/10.1007/s13253-023-00586-7). Defer this extension.

Domain precedents are Gao et al. (2014), *Multiscale climatological albedo look-up maps…*, **JARS** 8:083532, [doi:10.1117/1.JRS.8.083532](https://doi.org/10.1117/1.JRS.8.083532); Bright et al. (2015), *Radiative forcing bias of simulated surface albedo modifications…*, **Biogeosciences** 12:2195–2205, [doi:10.5194/bg-12-2195-2015](https://doi.org/10.5194/bg-12-2195-2015); and Duveiller, Hooker & Cescatti (2018), *A dataset mapping the potential biophysical effects of vegetation cover change*, **Scientific Data** 5:180014, [doi:10.1038/sdata.2018.14](https://doi.org/10.1038/sdata.2018.14). All share MODIS ancestry. Duveiller also averages black/white-sky albedo, unlike this project’s blue-sky weighting. Independent measurements exist in Betts & Ball (1997), *Albedo over the boreal forest*, **JGR** 102:28901–28909, [doi:10.1029/96JD03876](https://doi.org/10.1029/96JD03876), but their sites/seasons are not exact northeast analogues.

**Validity and recommended minimum.**

Credible matched observations or controlled temporal changes could expose an attenuated, exaggerated or wrong-sign cover response. Assigning that error specifically to excessive—or insufficient—location adjustment requires further evidence. Buffered CV tests geographically separated prediction, not fixed-place causal replacement.

Reuse existing contrasts, recovery and literature comparisons; propose only maps, term summaries and the diagnostic correction: **+95–140/−5, net +90–135 lines**, subject to Chris’s approval. Capacity jobs discard fits, so mapping all fifteen candidates is not automatically free.

**What verification misses.**

Anchors establish preservation, not attribution. Existing tests already cover exchange reversal, zero change and covariance. Add only term-sum reconstruction and a known-overlap concurvity case. Recovery uses 20 shared seeded replicates per truth/month; seed-1 identity and stochastic tolerances cannot validate those truths.

**Questions for Chris or Andria.**

- Is the target cover replacement under modern background conditions, or historical snow/climate effects? Code holds place/elevation fixed without explicit snow.
- Are published forest-class analogues acceptable qualitative evidence? Current comparisons remain exploratory.
- Has buffered CV been reopened, or does the recorded deferral stand?

**Not worth doing.** Causal percentage pies, unrestricted permutation of compositional fractions, another contrast framework, or choosing spatial flexibility to obtain a preferred sign. No existing-code deletion is justified here.

**Not checked.** No R, fits or pipeline executed; installed mgcv source unconfirmed. Literature identities/passages were checked manually, without the project’s reference-checker workflow.

Files read: project rules, README, brief, configurations, relevant scripts 1–8/helpers/tests, CV protocols/records/questions and permitted separation CSVs; tools: read-only shell, literature/documentation/source web retrieval, and delegated evidence checks; no files changed.