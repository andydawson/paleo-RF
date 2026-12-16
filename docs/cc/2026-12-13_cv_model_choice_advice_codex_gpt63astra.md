**Verdict.** Keep the nearby score choosing `loc100_linear`. Report the buffered reversal prominently and withdraw the claim that the choice holds for new places.

**Benefit.** The paper chooses its calibration for the prediction task most of the hindcast actually faces, while showing where that choice fails.

**Hand check.** Root mean squared error in albedo, from `buffered-590-fits/output/cross_validation_v2/comparison.csv:5,8,11`:

| Model | Nearby | Buffered 590 km | ≥838 km subset |
|---|---:|---:|---:|
| `loc12_linear` | 0.0727 | **0.1344** | **0.1402** |
| `loc30_linear` | 0.0706 | 0.1282 | 0.1279 |
| `loc100_linear` | **0.0494** | 0.1585 | 0.1565 |

Bold indicates selection. At 590 km, location 12's excess mean squared error divided by its paired standard error is 0.001618/0.001818 = 0.89. Location 100's is 0.008697/0.002907 = 2.99. Nearby, location 12 trails by 4.81. The rule correctly chooses the simplest qualifying model (`R/cross_validation.R:525–543`). The reversal matters.

**Findings.**

1. **Should-fix — the prediction claim.** Scripts 4–6 fit modern observations and predict changing cover at fixed coordinates and elevation (`4_calibration_model.R:93–101`, `5_calibration_eval.R:52–56`, `6_prediction_model.R:59–72`). I summed `cv-ranges/out/far_at_place.csv:2–37`. Of the 12.8% of historical weight outside modern cover ranges, 0.120314/0.128158 = **93.9%** lies at that month's fitted locations, 99.5% March–September but 76.6% December. These are ice-free-area weights, not forcing shares. Nearby validation is the closer geographic approximation. Buffered validation additionally demands prediction across substantial geographic gaps.

2. **Should-fix — distinguish prediction from vegetation response.** Nearby errors can favour a detailed surface that captures shared climate. Resampling blocks does not remove that advantage. Conversely, withholding nearby climate information can penalise a useful surface. Both candidates fit evergreen and summergreen slopes alongside location (`R/model_registry.R:70–81`). Location cancels between slices on the logit scale only. Neither score establishes the correct slopes.

   The existing northeast forest exchange makes this consequential. Holding open land at 6 ka and substituting 4.5 ka evergreen cover gives May albedo changes **+0.00282** with location 100 and **−0.00547** with location 12. The former interval spans zero (`cv2-holdouts/output/cross_validation_v2/separation/capacity.csv:20,26`, `R/cv_separation.R:59–70`). Neither sign is established historically.

**What the paper can claim.** Nearby selection supports better prediction of unfamiliar modern cover near training. Buffered selection would support choosing a simpler model for geographically separated prediction. The earlier ≥250 km check retained location 100 but concentrated 58% of its weight on 527/6,940 rows (`groups.csv:2–121`). The 838 km result reuses the 590 km fits (`tools/cross_validate_buffered.R:133–146`). Neither supplies independent confirmation.

Replace the obsolete account in `2026-11-29_cv_method_writeup_draft.md:99–103,141–165` and stale question-file wording at `:397–403`. Estimated documentation +22/−37 = −15 lines. No code change.

**Published precedent.** [Hu et al. 2018, JAMES, §3.4, DOI 10.1029/2018MS001403](https://agupubs.onlinelibrary.wiley.com/doi/full/10.1029/2018MS001403) separately tested boreal albedo transfer between regions. [Milà et al. 2022, Methods in Ecology and Evolution, DOI 10.1111/2041-210X.13851](https://besjournals.onlinelibrary.wiley.com/doi/full/10.1111/2041-210X.13851) found buffering generally overstated geographic interpolation error. [Trachsel and Telford 2016, Climate of the Past, DOI 10.5194/cp-12-1215-2016](https://cp.copernicus.org/articles/12/1215/2016/) explain the opposing biases of insufficient and excessive separation in palaeoclimate calibration. The recommendation remains scientific judgement.

**Switch cost.** Replace 12 all-days, 12 snow-free and 10 snowy prediction fits, excluding snowy July–August. Unchanged script 4 makes 544 fits including repeated comparisons. Repeat `cv2-winner`, `full-run-dalton`, `full-run-nadi1` sharing calibration, both `loc100-snow*-full` equivalents, `snow-mixing`, hemlock and hindcast comparisons, and winner-specific in-range and synthetic recovery checks. Retain existing seeds (`2026-11-06_cv_protocol_v2.md:168,209,276`, `verification/2026-12-12_snow-mixing.R:1–5,95–105`).

**Question for Chris and Andria.** Is geographic transfer itself a primary paper claim? If yes, choose buffered. Meanwhile retain the configured nearby choice. This remains open (`questions_for_andria_scientific_from_2026-10-20.md:478–481`).

**Not worth doing.** Averaging scores, choosing location 30 as a compromise, or another radius search.

**Not checked.** Verification establishes execution, not historical accuracy. No R runs, individual prediction reconstruction or formal reference-checker audit. Publisher passages checked.

Files read in full or part: project rules, requested CV records, questions, contract, configuration, scripts, helpers, tests, verification records and run CSVs. Tools: read-only shell, table arithmetic, literature searches and two delegated checks.