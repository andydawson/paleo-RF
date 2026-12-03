**Verdict.** Revise the draft before using it as the current methods description; accept Fable’s main corrections, with the qualifications below. No additional run is needed to correct the wording.

**Benefit.** Chris can draft methods that distinguish what the current code specifies, what recorded runs demonstrate, and what remains scientifically undecided.

**What this is / Who wrote it.** Codex’s single reconciliation of its [earlier review](/home/expert/Documents/contracting/Andria/paleo-RF-wt/plans/docs/cc/2026-12-02_methods_wording_review_codex_gpt6astra.md) with [Fable’s review](/home/expert/Documents/contracting/Andria/paleo-RF-wt/plans/docs/cc/2026-12-02_methods_wording_review_fable.md), including delegated source checks. “Draft” means [the methods draft](/home/expert/Documents/contracting/Andria/paleo-RF-wt/plans/docs/cc/2026-11-29_methods_draft_from_code.md); line references use the supplied worktree. Agreement below rests on source checks, not agreement between reviewers. No files were changed.

**Hand check.**

Fable’s forcing arithmetic agrees with `R/differences.R:143–158` and `scripts/8_radiative.R:114,138`. Using glacier albedo 0.68 and illustrative kernels −1.2 W m⁻² per percentage point and +120 W m⁻² per unit albedo:

| Cell | Older → younger ice fraction | Older → younger vegetation albedo | Mixed-albedo change | First split: vegetation + ice | Second split | Forcing |
|---|---:|---:|---:|---:|---:|---:|
| A | 0.6 → 0.2 | 0.25 → 0.15 | 0.256 − 0.508 = −0.252 | −0.040 − 0.212 | Same | +30.24 W m⁻² |
| B | 0.2 → 0.6 | 0.25 → 0.15 | 0.468 − 0.336 = +0.132 | −0.080 + 0.212 | −0.040 + 0.172 | −15.84 W m⁻² |

These fractions are **after adjustment**. Both splits sum correctly; darkening gives positive forcing. With equal cell areas of \(8×10^9\) m², the domain mean is 7.20 W m⁻² and the global equivalent is \(14.4×8×10^9/5.101×10^{14}=2.26×10^{-4}\) W m⁻².

Adding A’s intermediate state, ice fraction 0.4 and vegetation albedo 0.20, gives total changes −0.116 and −0.136, summing to −0.252. The vegetation allocations sum to −0.050, whereas the direct endpoint allocation is −0.040. **Totals telescope; component allocations need not.**

Fable’s readvance example also agrees: youngest-to-oldest fractions `(0, 0.5, 0.3, 0.1)` become `(0, 0.15, 0.30, 0.10)` in one simultaneous replacement. An advance remains (`R/differences.R:47–56`).

**AGREE — points already substantially shared.**

- **Fable 1–2:** Separate the historical runs from the current `loc100_linear` default; the default-change report contains configuration checks, not a pipeline run (`config.R:69–86`; `2026-11-29_model-default-loc100_report.md:11–23`).
- **Fable 2:** Remove the obsolete unverified/unmerged description of the far-cell check; its report verifies the selected model, far score and at-place share (`2026-11-29_cv-far-cells-4_report.md:82–87`).
- **Fable 4:** State the available-month denominator, distinguish absent rows from missing values, restrict telescoping to totals, and remove the proposed extra insolation weighting (`scripts/9_forcing_barplot.R:173–179`).
- **Fable 5:** Distinguish the direct albedo effect from IPCC ERF, as explicitly decided (`questions_for_andria_scientific.md:1130`).
- **Fable 7:** Name evaluation as in-sample and cite the actual statistics; table correlations use simulated medians, while plot annotations use deterministic predictions (`scripts/5_calibration_eval.R:129–136,159–165,219–224`).
- **Fable 8:** The forcing retains Monte Carlo variability because script 7a uses the simulated mean (`scripts/6_prediction_model.R:72–79`; `scripts/7a_alb_diff_full.R:124`).
- **Fable 10:** Snow-class means use yearly class-share weights; equal-year weighting applies to the all-days climatology (`tools/prepare_bluesky_albedo.R:529–548`).
- **Fable 11:** Equal slice/month weighting precedes outside-range restriction, and 1549466984 is the base seed rather than the resampling seed (`R/cross_validation.R:81–84`; `tools/cross_validate_albedo.R:31–34,148–158`).
- **Fable 12:** Identify the land-cover/forcing-ice discrepancy and delete “forcing is unaffected”; constant retained ice still scales vegetation change (`R/differences.R:143–148`).
- **Fable 14:** Qualify the 0.0003 W m⁻² result by model, kernel, normalisation and run; it is not established for the current selected model.
- **Fable 15:** Correct README’s two stale default-model statements and sharpen the outstanding questions in their existing locations (`README.md:35,99`; handover `:92–94`).
- **Fable’s wording nits:** Delete “nested-in-spirit,” distinguish selectable alternatives from defaults, mention that 50 BP is predicted too, and refresh citations; these are replacements within existing bullets.

Retain my earlier correction that Fable did not fully state: CV scores renormalise over represented groups, and selection uses paired **MSE** differences; RMSE is the reporting scale (`R/cross_validation.R:222–226,350–368`).

**Fable found these omissions or weaknesses in my first findings; I now confirm them.**

| Point | Re-check and consequence | Minimal correction |
|---|---|---|
| **Fable 3: temporal wording** | The draft’s categorical statement overlooks the neighbour averaging in `R/differences.R:53`. | Describe upstream interpolation and the subsequent averaging separately; replacement, zero net lines. |
| **Fable 5: fixed kernels** | Kernel extraction depends on month and position, not age (`scripts/8_radiative.R:56–91`). | Add that the same monthly kernels apply across the Holocene; about +1 line. |
| **Fable 5: positional validation** | The question remains open; Chris declined an additional gate spot check (`questions_for_andria_scientific.md:940–947`; changelog `:2257–2261`). | State the validation limit; about +1 line, no new check. |
| **Fable 6: convergence** | Script 4 prints diagnostics for ladder and prediction fits but does not reject diagnostic failure; spatial experiments lack that diagnostic (`scripts/4_calibration_model.R:48,80–83,101`). | Replace “convergence is checked” with those facts; zero net lines. |
| **Fable 9: readvance wording** | The younger member is replaced using original neighbours in one pass (`R/differences.R:47–56`). | Name the replaced slice and replacement order; zero net lines. |
| **Fable 10: snowy months and rationale** | The row requirement concerns the largest registered model (`scripts/4_calibration_model.R:32–36`); the historical 748/470/360 counts are recorded in the refit log `:19–24`. The snow decision concerns inadequate data, not absence of a snow effect (handover `:67–68`). | Explain the historical exclusion and preserve the narrower rationale; zero net lines. |
| **Fable 13: unequal periods** | The lengths are 450, 1,500, four times 2,000, and 1,500 years; aggregation does not divide by duration (`config.R:104`; `scripts/9_forcing_barplot.R:170–175`). | State that bars are changes over unequal periods and retain the open question; zero net lines. |

I also now confirm the ice comparisons’ **model-8 provenance directly**, rather than from matching rounded totals: the replay and NADI-1 specs copy `run1-main` predictions, whose saved configuration selects model 8 (`2026-11-18_ice-old-replay.R:16,78–81`; `2026-11-18_ice-nadi1-optimal.R:10,16–19`; `results/run1-main/config_used.R:8–10`). The numerical result itself remains unrecomputed.

**DISPUTE — necessary corrections to Fable’s proposed wording, worst first.**

1. **Should-fix — Fable 1: execution absence and preservation are overstated.**  
   “No run exists” exceeds the packet’s evidence. Use **“No report in this packet establishes a complete run of the current configuration.”** Also, “no run has confirmed” preservation after the ice changes is too broad: the old-ice replay checks identical original columns and forcing numbers, allowing new columns and relabelling, and passed (`2026-11-18_ice-old-replay.R:38–58`; report `:41–62`). That establishes preservation for the model-8 input, not a replay of the selected-model input. The identified current-run records would settle the remaining execution question. **Fix: replacement, zero net lines.**

2. **Should-fix — Fable 11: “more outside-range area weighs more” omits the slice denominator.**  
   Each slice is normalised by its own total ice-free area (`R/cross_validation.R:81–84`). Total/outside areas of 100/10 retain 10%; 10/2 retain 20%, despite less absolute outside area. Say **“a greater fraction of the slice’s ice-free area outside the modern range retains more weight.”** This arithmetic supplies the check. **Fix: replacement, zero net lines.**

3. **Should-fix — Fable 4: “a few per cent at most” is not an established bound.**  
   The code averages signed monthly forcings (`scripts/9_forcing_barplot.R:175`). January +1, February −1 and ten zero months give an equal-month mean of zero, but a non-leap day-weighted mean of \(3/365=0.00822\) W m⁻². Cancellation prevents the proposed relative bound. Keep **“month lengths are not used”**; the actual numerical effect requires calculation. **Fix: delete the unsupported magnitude claim.**

4. **Should-fix — Fable 3: “the pipeline interpolates nothing in space” replaces one unsupported categorical statement with another.**  
   Script 7a projects each ice raster before extraction (`scripts/7a_alb_diff_full.R:73–82`); the comparison tool records a resulting precision change (`tools/compare_ice.R:131–140`). Describe that operation without asserting the absence of resampling. Likewise, call `R/differences.R:53` neighbour averaging: it does not use ages to calculate interpolation weights. **Fix: replacements, zero net lines.**

5. **Should-fix — Fable 8: qualify Monte Carlo magnitude and reproducibility.**  
   \(s/10\) is an **estimated standard error** for a mean of 100 independent draws, not its realised error. “Differs slightly” is unsupported for period forcing. Exact replay also requires matching inputs and computational conditions (`R/random.R:14–15`; regression contract `:13–19`). The shortest adequate wording is: **“Finite simulated means make forcing seed-dependent; its period-level Monte Carlo variation has not been quantified here.”** **Fix: replace the proposed elaboration; no extra lines or run.**

6. **Should-fix — Fable 8: “every run” is false for both split rules.**  
   `run1-main` predates the exposed split (`results/run1-main/config_used.R:19–21`; changelog `:1992–1994`). Describe what **current defaults produce**, then identify historical sensitivity runs separately. **Fix: replacement, zero net lines.**

7. **Should-fix — useful deletion 5 misstates Andria’s decision.**  
   She declined reproducing the EGU slide, not all coarse-difference maps (`questions_for_andria_scientific.md:1115–1117`). Script 7 still produces those maps and differences (`README.md:102`; `scripts/7_plot_preds.R:372–381`). Keep a shortened map-method bullet unless Chris excludes those outputs from the paper. **Fix: replacement of draft L176, zero net lines.**

**UNRESOLVED — do not adopt these additions as verified facts.**

- Fable’s **“instantaneous”** description is not established by the cited decision, which says “direct albedo effect.” Retain that narrower wording until a supporting kernel-method passage is checked.
- Fable’s AR6 irrigation point is explicitly memory-based. The code selects `land_use` (`scripts/9_forcing_barplot.R:215–216`); its precise source definition was not checked.
- The differing readvance counts describe different records and potentially different supports. Neither count was recomputed; their difference alone does not establish a defect.
- Andria’s climate-proxy interpretation is already recorded (`questions_for_andria_scientific_from_2026-10-20.md:386–393`). It is not proof of what the fitted location term measures.

**Consolidated, ordered action list for the draft.**

These are wording recommendations, not authorisation for new methods or mechanisms. Counts estimate physical lines in the draft’s existing long-line format.

| Order | Action | Approximate line effect |
|---|---|---:|
| 1 | Delete resolved L13 and L215, unbuilt-method L216, and redundant MODIS land-cover subsection L53–55. Keep coarse-map coverage. | +0/−6 = **−6** |
| 2 | Refresh source/execution statements; merge L92–93 around the current default; update far-check status and completed-review status. Keep historical hashes and checks attached to their original revisions. | +12/−13 = **−1** |
| 3 | Correct calibration and input wording: snow-class weights, convergence reporting, snowy-month exclusion, snow rationale, in-sample evaluation, young bins, selectable alternatives and nesting shorthand. | +11/−11 = **0** |
| 4 | Replace interpolation/readvance descriptions; include 50 BP in hindcasting; correct the young-slice ice-effect statement. | +5/−5 = **0** |
| 5 | Correct forcing denominators, total-only telescoping, unequal-period interpretation and ERF comparison; add fixed-kernel and positional-validation limitations. | +10/−8 = **+2** |
| 6 | Correct CV weighting order, represented-group denominator, MSE selection scale and derived-seed wording. | +3/−3 = **0** |
| 7 | Separate configured sensitivities, recorded runs and pending glacier cases; state the finite-draw limitation without claiming its magnitude. | +9/−8 = **+1** |
| 8 | For retained results, attach configuration, support and provenance; do not create a separate results document automatically. | +9/−9 = **0** |

Estimated draft total: **+59/−63 = −4 lines**, plus like-for-like citation replacements. If Chris chooses methods-only bullets, delete the corresponding results bullets instead.

Outside the draft: two README replacements **+2/−2**; the misleading insolation comment in script 9 **+1/−1**; approximately **+3 lines** sharpening the two questions in the existing living scientific document. Overall estimate: **+65/−66 = −1 line**, excluding equal-count citation substitutions. No behavioural code, tests, schemas, dependencies, options or workflow stages are proposed.

**What the proposed verification misses.**

Fable’s four assertions should not become a new requirement for this wording correction:

- **Telescoping:** valid for complete total differences using adjusted fractions and the applicable fixed monthly glacier albedo. Existing tests already cover threshold telescoping and both partial-ice splits (`tests/test_differences.R:101–104,117–144`).
- **Sign and zero:** restrict the case to finite kernels of the documented sign. A missing CACK kernel gives missing forcing, including when albedo change is zero (`scripts/8_radiative.R:129–139`).
- **Raster equality:** the final fractions are deliberately adjusted (`R/differences.R:52–56`). Equality with raw raster values would reject intended behaviour. Any future extraction check must distinguish pre-adjustment, post-reprojection values from adjusted fractions.
- **Seeds:** two seeds show one realised difference, not a reliable estimate of Monte Carlo variability. Same-seed reproduction requires fixed inputs and computational conditions.

Reuse the existing missing-month and snow-mixture cases (`tests/test_forcing_breakdown.R:4–42`; `tests/test_bluesky_albedo.R:84–93`). If a focused executable addition is later requested, the combined CV weighting-order example remains useful.

Seed-1 identity establishes preservation under its recorded conditions; historical tolerances establish bounded differences from historical outputs. Neither proves scientific correctness or historical predictive accuracy.

**Questions for Chris or Andria.**

These remain questions; the read-only session has not entered or resolved them.

1. **Chris: which run supplies manuscript numbers, and which results belong in this draft?** Retain an identified historical run with its configuration, or use a subsequently evidenced current run. Meanwhile, the current default alone does not identify result artifacts.
2. **Chris and Andria: what claim should model selection support?** Prediction at new places, changed cover at known places, or both with distinct limits? The code continues to select `loc100_linear` using the nearby score; the location term’s scientific interpretation remains open.
3. **Andria: how should missing CACK winter months be handled?** Retain the available-month mean with disclosure, or assess a separately agreed alternative. Meanwhile, missing monthly sums are excluded.
4. **Chris and Andria: which ice conventions should the paper use?** The existing choices concerning young-slice ice, readvance averaging and split attribution remain open. Meanwhile, the code retains the carried ice, averages flagged fractions once, and supplies both split rules.
5. **Chris and Andria: retain changes over unequal periods, or adopt a fixed reference or rate?** Meanwhile, bars are period changes without division by elapsed years.
6. **Chris: retain simulated means and the existing draw-count choice, or consider a separately reviewed change?** Meanwhile, prediction uses 100 draws and a random recorded base seed; forcing has no propagated uncertainty interval.
7. **Chris, within the snow work: should the all-model row requirement remain?** Keep the present fitting set or agree a narrower one. Meanwhile, the largest registered model controls the stop, even when `loc100_linear` predicts.

The fixed-kernel assumption and kernel-position limitation remain disclosed scientific limits. The recorded decision declining an extra position check is not reopened here.

**Not worth doing.**

Drop five expansions from this wording task: another full run as a wording prerequisite; duplicate arithmetic tests; a youngest-pair readvance guard; a revived kernel-position gate; and an automatically created results note. None is needed to correct the identified wording defects. Also omit historical model-7 convergence detail and unrecomputed monthly sample counts from the current-method description.

**Not checked.**

No R, pipeline or tests were run; no project data contents or excluded request directory were opened; no web search occurred. Input hashes, kernel headers, fitted objects and empirical results were not independently recomputed. Published supporting passages and library implementations were not reverified. The worktree remained unchanged; no commit, push or external write was attempted.

Files read, wholly or in excerpts: the packet, AGENTS.md, CONTRIBUTING.md, supplied SKILL.md, README, both configurations, regression contract, cited R/scripts/tools/tests, question files and method/run/verification records; tool calls: **67 read-only shell calls (24 primary, 43 delegated), through 29 `functions.exec` calls, plus agent coordination**.