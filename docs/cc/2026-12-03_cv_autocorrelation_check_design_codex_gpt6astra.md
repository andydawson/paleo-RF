# CV autocorrelation check: design by Astra

**What this is:** the design for the saved-prediction check of spatial autocorrelation in the model choice, answering `2026-12-03_cv_autocorrelation_check_brief.md`.
**Who wrote it:** Astra (OpenAI Codex, gpt-6-astra, ultra effort, read-only), 3 December 2026, in the science-reviewer role.

**Verdict.** Proceed with the saved-prediction check; it can establish sensitivity of model choice, but cannot establish spatial independence.

**Benefit.** Give the paper defensible evidence about sensitivity to geographic separation, while identifying 250 km honestly as a judgement.

**Findings.** Chris’s “tokenistic” assessment is fair **for controlling spatial dependence in selection**: `R/cross_validation.R:32–34` selects nearby observations, while block resampling at `:230–240` changes uncertainty, not training–validation separation. The far check is meaningful but limited: the recorded 1.33-SE margin concerns `loc30_tp50`, whereas the 48% western-Alaska contribution concerns the margin against `loc100_tp50`; these are different comparisons. I found no arithmetic defect in the existing score.

**Design.**

1. **Measure held-out error structure.** Use signed response-scale errors, `predicted − observed`, from saved directional predictions for `loc100_linear`, its matched no-location model `lin_cover_noloc`, and `mod8`. Keep all twelve months and each holdout separate. Use identical positive-target validation rows across these models, before applying geographic cutoffs; retain original feasibility and disclose unavailable predictions.

   Calculate the empirical semivariogram
   \[
   \gamma(B)=\frac{1}{2N_B}\sum_{i<j,\ d_{ij}\in B}(e_i-e_j)^2.
   \]
   Use distinct-cell pairs within the same month and holdout, never pairs across overlapping holdouts. Reuse `nearest_km()` with a single reference cell for pair distances. These are **validation-to-validation** distances, distinct from saved nearest-training `km`.

   Use fixed 100-km bins from 0 to 2,000 km; show pair counts and each series’ residual variance as a reference. Empty bins remain blank. Describe a range only where a sustained plateau is visible; otherwise report unresolved or beyond the plotted extent. Bins and visual range interpretation are project judgements, not published prescriptions.

2. **Rescore distance sensitivity.** Evaluate `<d` and `≥d` at **100, 250 and 500 km**, plus distinct bin-edge endpoints of clearly supported range intervals, recorded from the curves before examining new rankings. Do not collapse differing monthly ranges into an automatic maximum or buffer.

   Extend `tools/check_cv_far_cells.R`; parameterize `cv_scoring_rows()` narrowly, preserving its default. Reuse frozen groups, historical weights, `cv_score()` and `cv_choose()`. Keep original candidate eligibility fixed across distances: the current far checker’s eligibility expression at `:46` could otherwise revive a failed candidate when a month disappears.

   Apply the existing ten-block requirement separately to each side’s holdout-month, restricted to originally fitted holdouts. Missing groups retain missing weight; scores renormalize over represented groups. Reuse 1,000 paired block resamples and `SEEDS$resample`. Pairing is across candidates within a subset, not across thresholds.

3. **Output.** One table, indexed by cutoff, side and candidate: RMSE, paired MSE difference/SE, leader and one-SE choice, represented weight, supported holdout-months, cells/blocks, missing-group resamples, and largest block/direction contributions. Identify lost months/groups explicitly. One figure: monthly-by-holdout semivariograms with the three model curves and pair counts. Reuse the recorded at-place result rather than rebuilding it.

**Precedent.** Telford, R. J. & Birks, H. J. B. (2009), *Evaluation of transfer functions in spatially structured environments*, **Quaternary Science Reviews 28**, 1309–1316, defines binned variograms but makes residual range method-dependent (§§3, 5). [DOI](https://doi.org/10.1016/j.quascirev.2008.12.020). Trachsel, M. & Telford, R. J. (2016), *Technical note: Estimating unbiased transfer-function performances in spatially structured environments*, **Climate of the Past 12**, 1215–1223, documents variable residual-range estimates (§§2, 4). [DOI](https://doi.org/10.5194/cp-12-1215-2016). Roberts, D. R. et al. (2017), *Cross-validation strategies for data with temporal, spatial, hierarchical, or phylogenetic structure*, **Ecography 40**, 913–929, explains how predictors conceal residual dependence (pp. 920–924). [DOI](https://doi.org/10.1111/ecog.02881). Thus neither selected-model nor no-location GAM residuals certify independence.

**Hand check.** Two equally weighted groups contain errors 0.1 and 0.3, at nearest-training distances 100 and 250 km. At cutoff 250, near MSE is 0.01 and far MSE 0.09; each represents half the target. At 500, near MSE is 0.05. Their pair contributes \((0.1-0.3)^2/2=0.02\) to its semivariogram bin. Existing score arithmetic agrees; this miniature does not satisfy production feasibility.

**What verification must add.** Through `tools/verify_change.R`, reproduce existing near/far-250 results; check the hand case, cutoff boundaries, missing-group denominators, fixed eligibility, contribution sums, and exclusion of self/cross-holdout pairs. The diagnostic needs no random sampling. Seed-1 pipeline anchors and simulation tolerances cannot validate its statistic.

**Decision rule, stated beforehand.** Call the choice robust **to this sensitivity check** if `loc100_linear` remains the one-SE choice throughout evaluable cutoffs, with coverage limitations stated. Recommend buffered refits if supported choices change, or missing coverage/unresolved ranges prevent examining adequately separated observations. Even universal agreement does not establish independence; Chris retains the build decision.

**Scope and cost.** Remove duplicated distance filtering and superseded single-cutoff reporting. Estimate **+150/−45 code**, **+50 tests/specification**, **+150/−15 records = +350/−60, net +290 lines**, including follow-up records. Files: the existing far tool, `R/cross_validation.R`, its tests, a dated verification spec/report, README, method/decision/question records and changelog. No configuration or pipeline changes.

**Questions for Chris or Andria.** After results: retain protocol 2 with bounded claims, or authorize buffered validation? Meanwhile its selector remains unchanged.

**Not worth doing.** Automatic range fitting, radius optimization, new dependencies, regional reweighting, or extra uncertainty gates.

**Not checked.** No R, binary predictions or new results were evaluated. Primary papers were checked directly; no dedicated reference checker was available. Files remained unchanged.

Files read: project rules, README, protocol/design/review/decision records, questions, regression contract, relevant code/configuration/tests/specifications and permitted CSV headers; tools: read-only shell commands, delegation and published-literature lookups.