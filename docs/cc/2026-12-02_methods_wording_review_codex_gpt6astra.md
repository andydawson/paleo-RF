**Verdict.** Revise before using this as the current methods description. The principal forcing arithmetic agrees with the code; execution status, averaging rules and several scientific claims need correction.

**Benefit.** This gives Chris methods bullets that describe the implemented analysis and its demonstrated execution without overstating either.

Reviewed [the draft](/home/expert/Documents/contracting/Andria/paleo-RF-wt/plans/docs/cc/2026-11-29_methods_draft_from_code.md) against code `50649fb`, as requested. Draft line references below refer to that file. No files were changed.

**Hand check.**

For one month, take glacier albedo \(g=0.68\), vegetation albedo changing from 0.20 to 0.30, and two cells with these **post-adjustment** ice fractions:

| Cell | Ice fraction, older → younger | Mixed albedo, older → younger | Total change | First split: vegetation + ice | Second split: vegetation + ice |
|---|---:|---:|---:|---:|---:|
| A, retreat | 0.7 → 0.3 | 0.536 → 0.414 | −0.122 | 0.030 − 0.152 | 0.030 − 0.152 |
| B, advance | 0.3 → 0.7 | 0.344 → 0.566 | +0.222 | 0.070 + 0.152 | 0.030 + 0.192 |

For example, B’s younger albedo is \(0.7(0.68)+0.3(0.30)=0.566\). Both splits sum to the endpoint change. These calculations agree with `R/differences.R:143–158`; the advance and retreat cases already appear in `tests/test_differences.R:117–144`. All albedos and mixture weights remain within [0,1]. The cover-composition check separately requires finite, nonnegative ET, ST and OL summing to one (`R/preparation.R:76–86`).

With an illustrative HadGEM3/CAM5 kernel of −2 W m⁻² per percentage point, the forcings are:

- A: \(-0.122×100×(-2)=+24.4\) W m⁻².
- B: \(+0.222×100×(-2)=-44.4\) W m⁻².

A CACK kernel of +200 W m⁻² per unit albedo gives the same answers after the code’s sign reversal. Positive therefore means warming. For areas \(2×10^{10}\) and \(10^{10}\) m², the domain mean is \(4.4/3=1.4667\) W m⁻²; the global equivalent is \(4.4×10^{10}/5.101×10^{14}\approx0.0000863\) W m⁻². This agrees with `scripts/8_radiative.R:105–139` and `scripts/9_forcing_barplot.R:170–179`.

The full readvance adjustment needs a separate check: ascending-age fractions `(0.95, 0.95, 0.90, 0.10)` become `(0.95, 0.925, 0.525, 0.10)` in one simultaneous averaging step. Advances remain. This agrees with `R/differences.R:47–56`; the draft correctly avoids claiming monotone retreat.

For stochastic behaviour, the configured counts remain 100 for evaluation and prediction. Scripts 5 and 6 each obtain and record their own base seed; call seeds include script, month and call identity (`R/random.R:19–29`). The forcing uses simulated draw means, so omitting uncertainty intervals does not make its numerical estimates free of Monte Carlo noise. Wording corrections would not change the random stream.

**Findings.**

1. **Should-fix — remove resolved status statements and separate the execution configurations.**  
   **Draft:** configuration statement, lines 10–13; §2, 92–93; §6, 182, 209–216 and 224.

   `config.R:69–86` now records Chris’s decision and selects `loc100_linear`. The far-cell check is verified and merged: `docs/cc/verification/2026-11-29_cv-far-cells-4_report.md:19–85` and `2026-11-27_handover_to_laptop.md:20–26`. The discrepancy and “not yet verified/not on trunk” statements are obsolete.

   The completed run at `d0ed354` used model 8, confirmed by that commit’s configuration. The winner’s earlier run at `1d31cfc` used model and seed overrides (`2026-11-07_cv2-winner.R:14–15`). The default-change report contains configuration tests, with no pipeline scripts executed (`2026-11-29_model-default-loc100_report.md:11–23`). These are different execution scopes.

   **Consequence:** readers could identify model-8 results as results from the current selected model. Also, “does not check numbers” is too broad: the full-run report includes numerical breakdown tests and script 10 checks its totals internally.

   **Corrected wording:**  
   “The current configuration selects `loc100_linear`, following Chris’s decision of 29 November. The migration’s complete run at `d0ed354` used model 8; an earlier complete run at `1d31cfc` used the selected model with base seed 1549466984. These reports establish completion and internal checks, without an external numerical reference for the current analysis. The far-cell check passed verification and was merged; it accompanies the nearby selection score.”

   Delete the resolved code-default discrepancy, while retaining Andria’s open question about what scientific claim the selection supports. Keep the old configuration hash attached to its original revision.

   **Check:** compare the historical configurations, override specs and cited reports. No new run is needed to correct these statements. **Line effect:** replaces wording and removes two obsolete bullets.

2. **Should-fix — state the actual denominator of the monthly forcing mean.**  
   **Draft:** §5, lines 167–173.

   `scripts/9_forcing_barplot.R:173–178` sums pairs with `na.rm=FALSE`, then averages months with `na.rm=TRUE`. Consequently, a missing pair value makes that cell-month’s period sum missing, and the monthly mean uses only months with a value. The denominator can differ between cells and kernels. The CACK issue is explicitly documented at script lines 103–106.

   **Consequence:** “months are averaged with equal weight” can be read as division by twelve everywhere. The difference is numerical: in the existing two-cell example, monthly sums are A `(3,6)`, B `(NA,9)`, areas `(2,1)`, Earth area 100. The code gives
   \[
   [2(4.5)+1(9)]/100=0.18.
   \]
   Treating B’s missing month as zero gives 0.135.

   The same paragraph’s telescoping statement needs to name **total variants**. The separate vegetation and ice allocations need not telescope individually to allocations calculated directly between period endpoints. Finally, delete “and insolation” from line 173: the monthly kernels already enter before averaging; the explicit weighting omission here is month length.

   **Corrected wording:**  
   “For each cell and kernel, pair forcings are summed within the period. Total variants telescope to the period’s endpoint albedo change multiplied by that month’s kernel. The cell’s period sums are averaged over months with nonmissing values, giving those months equal weight. Domain means use the areas of cells with a mean; global equivalents divide the summed flux anomaly by Earth’s area. Month lengths are not used.”

   **Check:** `tests/test_forcing_breakdown.R:4–42` already exercises missing-month denominators. **Line effect:** replaces four existing lines; no additional mechanism or test is needed.

3. **Should-fix — delete the unrestricted claim that the young-slice ice discrepancy leaves forcing unaffected.**  
   **Draft:** §1, line 70.

   The cited `questions_for_andria_scientific.md:630` compares the land-cover product’s young-slice ice flags with the Dalton forcing fractions. “The two ice sources” now appears immediately after Dalton/NADI-1 alternatives and can name the wrong comparison.

   More importantly, zero **change in ice fraction** does not imply that the retained ice fraction has no effect on partial-ice forcing. From `R/differences.R:143–148`, constant \(f=0.2\) and vegetation change \(0.3-0.2\) give total change \(0.8×0.1=0.08\), whereas setting ice to zero gives 0.10.

   **Consequence:** the sentence understates the scientific significance of the unresolved young-slice convention.

   **Corrected wording:**  
   “[open] The land-cover product’s ice flags and the Dalton forcing fractions disagree at the young slices. Constant retained ice gives no ice-change term, but still reduces the vegetation contribution through the ice-free fraction. The young-slice ice convention remains unresolved.”

   **Check:** the constant-fraction calculation above settles the arithmetic without project data. **Line effect:** replaces one bullet.

4. **Should-fix — specify the order of CV weighting, its score denominator and the selection scale.**  
   **Draft:** §6, lines 185–201; §7, line 231.

   The protocol explicitly assigns equal slice/month weight **before restricting to outside-hull mixtures** (`2026-11-06_cv_protocol_v2.md:32`). Code implements that order in `R/cross_validation.R:81–84`, followed by the restriction in `tools/cross_validate_albedo.R:148–158`. The retained outside-range target therefore need not give slices or months equal weight.

   Scores are renormalised over represented groups (`R/cross_validation.R:222–226`). Selection and paired standard errors use **MSE**, while RMSE is its square root for reporting (`:350–368`). The stated seed is the base; the bootstrap uses a derived seed (`tools/cross_validate_albedo.R:31–34`).

   **Consequence:** the present wording permits a different score, potentially a different selected model, and a misinterpretation of the quoted standard-error multiples.

   **Hand example:** two slices initially receive weight 0.5 each. If their outside-range fractions are 0.1 and 0.5, retained weights are 0.05 and 0.25, giving relative weights 1/6 and 5/6—not 1/2 each.

   **Corrected wording:**  
   “Each historical slice and month receives equal weight before retaining outside-range mixtures; within a slice, weights follow ice-free area. Group mean squared errors are combined using these frozen weights, renormalised over represented groups. The one-standard-error rule uses paired MSE differences; RMSE is reported for readability. Base seed 1549466984 generates separate seeds for block resampling and other stochastic calls.”

   **Check:** existing `tests/test_cross_validation.R:40–61, 76–87` covers the score denominator, selection rule and initial weights. The small restriction example supplies the missing explanatory step. **Line effect:** replaces existing sentences.

5. **Should-fix — distinguish snow-class averaging from equal-year all-days averaging.**  
   **Draft:** §1, line 44; §2, lines 98–99.

   `tools/prepare_bluesky_albedo.R:529–548` weights each yearly snowy or snow-free mean by that class’s share of the year’s qualifying retrievals. Equal weighting of years applies to the all-days mean.

   **Consequence:** applying line 44’s description to the snow-specific targets would reproduce different calibration data.

   For two years with ten retrievals each, let snowy observations be nine at 0.8 in year one and one at 0.4 in year two; all remaining observations are snow-free at 0.2. The implemented snowy mean is
   \[
   (0.9×0.8+0.1×0.4)/(0.9+0.1)=0.76,
   \]
   rather than the equal-year snowy mean 0.60. Its 0.5 snow share reconstructs all-days albedo correctly: \(0.5×0.76+0.5×0.2=0.48\).

   **Corrected wording:**  
   “Snowy and snow-free calibration targets use yearly class means weighted by that class’s share of qualifying retrievals, preserving the decomposition of the all-days mean into snowy, snow-free and unknown-snow components.”

   **Check:** `tests/test_bluesky_albedo.R:84–93` already checks the mixture identity across unequal years. **Line effect:** expands the existing snow-calibration bullet, without adding a workflow or test.

6. **Should-fix — distinguish the calculated albedo effect from IPCC effective radiative forcing.**  
   **Draft:** §1, line 79; §5, line 170.

   Script 8 multiplies albedo changes by kernels; script 9 rescales the resulting flux anomaly to Earth’s area. Neither operation estimates rapid adjustments. The explicit decision at `questions_for_andria_scientific.md:1130` requires this distinction.

   **Consequence:** sharing a global W m⁻² axis can suggest the Holocene estimate and IPCC ERF are the same physical quantity.

   **Corrected wording:**  
   “The global-equivalent direct shortwave albedo effect is displayed beside IPCC effective radiative forcing; the Holocene calculation does not estimate the rapid adjustments included in ERF.”

   **Check:** trace `scripts/8_radiative.R:99–139` into `scripts/9_forcing_barplot.R:170–179, 206–222`. **Line effect:** extends an existing comparison bullet.

7. **Should-fix — narrow the interpolation claim to what is established.**  
   **Draft:** §3, line 110.

   Interpolation of the Dalton margins **to time slices** is not evidence of a particular spatial interpolation method. Its method and maker remain unknown. “The pipeline itself only reads values at cell centres” also overgeneralises beyond the current table attachment and raster extraction steps.

   **Consequence:** an unestablished preprocessing method becomes a categorical statement.

   **Corrected wording:**  
   “The land-cover input was spatially interpolated upstream. The supplied Dalton raster was interpolated to the time slices by an undocumented procedure. The current pipeline matches the prepared calibration tables by cell centre and extracts ice fractions and kernels at cell locations.”

   **Evidence/check:** `R/preparation.R:107–110`, `scripts/7a_alb_diff_full.R:64–82`, `scripts/8_radiative.R:64–90`, and `config.R:124–129`. **Line effect:** replaces one bullet and removes the unsupported “only” claim.

8. **Nit — repair misplaced citations and remove misleading shorthand.**  
   **Draft:** §1, line 84; §2, lines 96–102.

   - Line 97 cites `scripts/5_calibration_eval.R:22–56`, which selects and saves the model. The reported statistics are at `:159–165, 194–224`. More precise wording is: “The table reports correlation of simulated medians with observations, quantiles of median-minus-observed errors, and observed-cell coverage of simulated 95% intervals.” Plot annotations separately use deterministic-mean correlations.
   - The handover references have moved: glacier decision `:65–66`, snow-covariate decision `:67–68`, weighting work `:69–72`.
   - Delete “nested-in-spirit” at line 96. The source explicitly says the ladder is not nested (`scripts/4_calibration_model.R:53–56`).

   **Consequence:** readers currently land on unrelated evidence or receive an unnecessary suggestion of nesting. **Check:** direct source comparison suffices. **Line effect:** replacements plus a short deletion.

Estimated wording-only edit size, retaining the draft’s long-line format: approximately **+30/−32 = −2 lines**. No code, tests, schemas, dependencies or architectural additions are proposed.

**What the proposed verification misses.**

This is a wording review, so the relevant checks are source comparisons and small arithmetic cases, not another full pipeline run.

- The seed-1 anchor establishes reproducibility under its recorded settings and environment. Historical unseeded tolerances establish bounded differences from those historical outputs. Neither validates the current scientific method or adds coefficient or land-cover uncertainty.
- The full-run reports establish completion and their listed checks. They do not establish historical albedo accuracy or independently validate the forcing magnitudes.
- Existing tests already cover the two partial-ice splits, threshold endpoints, missing-month aggregation and snow-component reconstruction. Reuse those cases when checking revised wording.
- If a focused executable check is added through the existing verifier, the useful missing assertion is the **combined CV weighting order**: equal slice weights, then outside-hull restriction, then normalisation over represented groups. The example in finding 4 gives its expected result.
- The far-check report directly verifies the selected model, far score and approximately 93.9% at-place share. It does not individually certify every quoted margin, cell count or bootstrap count in the draft.

**Questions for Chris or Andria.**

These are proposed entries or references for the main session; the question files were left unchanged.

1. **Which completed run should supply the manuscript’s reported numbers?** Options are the earlier selected-model run or a later run with an explicitly identified configuration and output lineage. Meanwhile, `config.R` selects `loc100_linear`, but that setting alone does not identify the manuscript’s result artifacts.
2. **How should CACK’s missing winter months be presented?** Retain the implemented available-month average with an explicit qualification, or assess another treatment through a separately agreed scientific change. Meanwhile, the code excludes missing monthly sums from each cell’s denominator.
3. **What young-slice ice convention should the paper use?** Retain the carried-forward 1 ka fractions or adopt another supported convention. Meanwhile, those fractions influence both the ice-change term and the area receiving vegetation change; finding 3 should be corrected regardless of the eventual choice.

**Not worth doing.**

Two possible code expansions were dropped: duplicate tests for arithmetic already covered, and a new youngest-pair readvance guard. The latter is a documented limitation, not an observed failure established by this packet. Neither belongs in a methods-wording correction.

NADI-1’s conservation statement already specifies an equal-area projection. Its difference from script 7a’s spherical areas is worth preserving in the source record, but I would not make that an additional blocker or demand a new area framework.

**Not checked.**

- No R, pipeline or tests were executed; no project data files or excluded request directory were opened.
- Input hashes, kernel headers, fitted objects, empirical counts and quoted result tables were not independently recomputed.
- Published references and their supporting passages were not reverified. The supplied skill was read; no separate paper-tools profile was identified.
- No finding claims agreement with the parallel reviewer. No reconciliation has occurred.
- The worktree remained clean. No commit, push or external write was attempted.

Files read, wholly or in excerpts: AGENTS.md, CONTRIBUTING.md, README.md, supplied skill, brief/draft, both configurations, relevant preparation/model/random/CV/difference/forcing helpers, scripts 1–2 and 4–10 including 7a, preprocessing/CV tools, cited tests, regression contract, question files, protocol/decision/handover/changelog/refit records, verification specs/reports and saved refit manifests; tool calls: 27 exec batches containing 71 read-only shell calls across this review and two delegated source audits, plus two agent spawns and seven coordination messages.