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
