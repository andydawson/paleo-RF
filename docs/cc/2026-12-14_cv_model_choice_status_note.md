# Which cross-validation score chooses the albedo model: where things stand (14 December 2026)

A working note, not a decision. Chris, 13 December: "I don't think anything is finalised yet. I might still want to use
the buffered choice of model ... let's not finalise everything, but keep making detailed notes so that we can finalise
the methodology once we're happy that we've got the final version." The method draft and the dated decisions file are
therefore left as they are; this note collects what the final write-up will need.

## Results (verified)

Buffered cross-validation, merged 13 December (4c47bc7; reports `verification/2026-12-13_buffered-cv-score_report.md`
and `..._buffered-cv-merged_report.md`). Root mean squared error in albedo:

| Model | Nearby | Buffered, 590 km | Re-scored, 838 km |
|---|---:|---:|---:|
| loc12_linear | 0.0727 | **0.1344** (chosen) | **0.1402** (chosen) |
| loc30_linear | 0.0706 | 0.1282 (best) | 0.1279 (best) |
| loc100_linear | **0.0494** (chosen, best) | 0.1585 | 0.1565 |

The choice rule: the simplest model whose score is within one standard error of the best (`R/cross_validation.R:518-543`).
15,294 test cells, median 862 km from training; 1 of 2,160 fits did not converge (lin_cover, May, one split).

## What the reviewers agree on (Astra 6.3 and Fable)

- Keep loc100_linear provisionally; report the buffered reversal plainly.
- The hindcast predicts at fitted places: 93.9% of the ice-free weight outside today's cover ranges lies at a fitted
  location that month (99.5% March to September, 76.6% December). That favours the nearby score.
- Neither score tests the cover slopes the forcing uses: both are albedo errors at withheld cells, and the place term
  cancels in the change between slices at one cell. The models differ there: in the northeast, holding open land, loc12
  darkens in April and May (−0.024, −0.005), loc100's May change (+0.003) is unresolved.
- No significance language: the resampled standard errors treat 5-degree blocks as independent though they share fits,
  so they are too small by an unknown amount. Report the errors, not "3 standard errors".
- The 838 km score reuses the 590 km fits: not independent confirmation.
- Scored 500 km or more from training within the nearby run, loc100 does best (0.097 against 0.169 and 0.270, 122 cells).
- The cited papers (Hu et al. 2018; Milà et al. 2022; Trachsel and Telford 2016) bear on estimating accuracy and on
  reporting transfer separately, not on sizing a location term.
- The "choice holds for new places" wording in `2026-11-29_cv_method_writeup_draft.md:117-165` and the decisions file
  (`2026-11-26_cv_spatial_folds_decisions.md:26-29`) will need replacing when the method is finalised (about +35 lines net).

## Where they differ

Fable: loc12's April-May sign is suspect, being the sign a model without location terms gives when no cover effect is
planted. Astra: that test was not run with loc12, so it shows nothing either way.

## Open

- The loc12_linear full run (spec `verification/2026-12-14_loc12-full.R`, approved 13 December) and its comparison with
  full-run-dalton: which forcing results by period and region, and over the hemlock decline, survive either choice.
- Andria's questions: scientific question file, section 12.

## The loc12_linear run against loc100_linear (16 December 2026)

Full run with loc12_linear, otherwise as full-run-dalton (report `verification/2026-12-15_loc12-full_report.md`, PASS;
script 4 1,269 min). Comparison by `tools/compare_cv_hindcasts.R` in
`paleo-RF-verify/8c6a993/.rundirs/loc12-full/comparison/` (`forcing_by_period.csv`, `northeast_by_month.csv`).
Annual means, W/m², vegetation part unless stated; loc100 → loc12.

Study area:

| Period | HadGEM3 | CAM5 | CACK | HadGEM3 total (with ice) |
|---|---|---|---|---|
| 0.05-0.5 ka | −0.136 → −0.391 | −0.133 → −0.381 | −0.116 → −0.343 | −0.136 → −0.391 |
| 0.5-2 ka | −0.090 → −0.363 | −0.104 → −0.424 | −0.090 → −0.370 | −0.087 → −0.356 |
| 2-4 ka | +0.053 → −0.004 | +0.008 → −0.196 | +0.021 → −0.114 | +0.062 → +0.008 |
| 4-6 ka | +0.109 → +0.149 | +0.113 → +0.119 | +0.104 → +0.106 | +0.201 → +0.253 |
| 6-8 ka | +0.075 → +0.228 | +0.114 → +0.330 | +0.079 → +0.235 | +1.537 → +1.792 |
| 8-10 ka | −0.046 → −0.208 | +0.007 → −0.033 | −0.009 → −0.099 | +4.949 → +4.860 |
| 10-11.5 ka | −0.030 → +0.310 | +0.046 → +0.581 | −0.006 → +0.384 | +2.874 → +3.139 |

Northeast, hemlock decline (4.5-6 ka): HadGEM3 −0.833 → −1.190; CAM5 −0.665 → −1.059; CACK −0.618 → −0.892. Same
sign (cooling) under both models and all kernels; stronger with loc12. By month the 6 → 4.5 ka albedo change agrees in
June to October (brightening) and differs in winter and spring: January −0.039 → +0.048, December −0.041 → +0.015,
March +0.031 → −0.000, April −0.003 → −0.026, May +0.003 → −0.007.

Reading (mine, not reviewed): totals, which the ice dominates from 6 ka back, barely depend on the choice. The vegetation
part does: under loc12 it is about three to four times larger in the last 2,000 years, changes sign in 2-4 ka (all
kernels) and 10-11.5 ka (HadGEM3, CACK), and keeps its sign in 4-6 and 6-8 ka and over the hemlock decline. The winter
northeast months, where the location term and snow matter most, carry the disagreement.
