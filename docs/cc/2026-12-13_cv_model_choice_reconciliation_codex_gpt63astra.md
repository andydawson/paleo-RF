**Verdict.** Keep `loc100_linear` provisionally. Report the buffered reversal and compare the two selected models’ all-days forcings before claiming robustness.

**Benefit.** Readers can see which forcing conclusions depend on how the calibration was chosen.

**Hand check.** Numbers below denote location basis size with linear cover. Nearby albedo RMSE favours 100 over 12 (0.0494 versus 0.0727). At 590 km, 30 minimises RMSE (0.1282), ahead of 12 (0.1344) and 100 (0.1585). Since 0.001618 < 0.001818 (paired mean-squared-error difference and standard error), the simplicity rule chooses 12. The ≥838 km subset reuses those fits and also chooses 12 (`comparison.csv:5,8,11`, `R/cross_validation.R:525–543`, `cross_validate_buffered.R:133–146`).

**Findings and paper claims**

- **4 AGREE, nit.** Delete the new-place generalisation and obsolete buffer account (`2026-11-29_cv_method_writeup_draft.md:117–165`). Preserve the dated decision and append the reversal (`2026-11-26_cv_spatial_folds_decisions.md:26–39`).
- **1 AGREE, should-fix.** 0.120314/0.128158 = 93.9% of outside-range ice-free weight lies at fitted locations (`far_at_place.csv:2–37`). That favours nearby geography. Both designs score withheld modern levels. Neither validates fixed-place changes or historical forcing. Location cancels in logit differences but affects albedo magnitude (`R/model_registry.R:70–81`). April responses are nonmonotonic. Synthetic location complexity had median 2 effective degrees of freedom versus 91 in April (`terms.csv:33–1178`).
- **2 AGREE, should-fix, with qualifications.** Andria favoured spatial blocking. **DISAGREE** that she approved this particular selection rule or that nearby errors measure performance at fitted cells (`questions_for_andria_scientific_from_2026-10-20.md:388–403,478–481`).
- Evergreen fell in all 83 northeast cells. Holding open land fixed, 12 darkens April/May (−0.0243/−0.0055, conditional intervals exclude zero). May for 100 is +0.0028, unresolved. **DISAGREE** that this establishes the hemlock change (`endpoints.csv:85–167`, `capacity.csv:2–26`, `R/cv_separation.R:65–70`). The synthetic null produced similar signs without location, leaving 12 untested (`summaries.csv:35,89`). January signs check, but published guides separate snow states (`cover_contrasts.csv:41,83`, `published_guide.csv:117–192`).
- **AGREE** ≥500 km saved errors favour 100 (0.097), but the rule selects no location on 122 cells representing 44.7% of target weight (`distance_scores.csv:82–91`).
- **AGREE** omit significance language. The 2.99 compares 100 with 30. Five-degree blocks share fits and geographic gaps, yet resampling holds fits fixed. Standard-error bias remains unquantified (`feasibility.csv:5`, `R/cross_validation.R:320–332`).
- **3 AGREE, should-fix.** [Hu §3.4](https://doi.org/10.1029/2018MS001403) tests regional transfer separately. [Milà](https://doi.org/10.1111/2041-210X.13851) found buffering often overestimated interpolation error. [Trachsel and Telford](https://doi.org/10.5194/cp-12-1215-2016) support range-based buffering and warn about both biases. **DISAGREE** that their recipe specifies Chris’s median across 34 no-location ranges (`2026-12-04_buffered_cv_brief.md:46–63`). None chooses location complexity.

**Verification. AGREE** on one new run through script 10. 12×(8+7+1)=192 fits, 180 repeated comparisons, one fit-free comparison. Reuse matching `50649fb/full-run-dalton` or `full-run-nadi1`, seed 1549466984, 100 draws, nearby CV files and `--fill-missing`. No pipeline edits. One verification spec and report required (`cv_protocol_v2.md:209,276`, `verification/README.md:13–16`).

`tools/compare_cv_hindcasts.R:107–123,262–298,435–461` checks totals and telescoping. Report regional vegetation, ice and total by period and kernel. Script 9 supplies global equivalents. This answers all-days sensitivity for one ice reconstruction. Mixed snow already reverses 100’s April northeast HadGEM3 vegetation forcing (+0.29 to −0.93 W/m², `hemlock_by_month_and_run.csv:22,25`). A full switch costs 544 script-4 fits plus winner-specific checks.

**Questions**

- Andria, should nearby prediction (100) or geographically separated prediction (12) choose the primary model?
- Andria, publish both forcings together or put sensitivity in the supplement?
- Chris, approve one all-days comparison using Dalton or NADI-1, or defer?

**Not worth doing.** Compromise model, another radius, recovery reruns for sensitivity alone, or repairing [intercept-only overlap](https://raw.githubusercontent.com/cran/mgcv/1.9-4/R/mgcv.r).

Estimated records +52, wording +25/−42, total +77/−42 = +35 lines.

**Not checked.** No R, binary predictions or formal reference-checker audit.

Files read included rules, reviews, methods, code, tests and run tables. Tools used were read-only shell, arithmetic, web and two delegated checks.