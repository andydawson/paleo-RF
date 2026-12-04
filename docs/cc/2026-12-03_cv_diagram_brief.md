# Brief: a pictorial explanation of the cross-validation sampling (design, then review, then build)

Given on 3 December 2026. Astra (Codex, `science-reviewer` role copied in, ultra effort) designs; Fable
(`science-reviewer`) reviews adversarially; an Opus agent builds. Chris's rules on simplicity and architectural
additions apply. Deadline: the figures must exist by 13:30 today for Chris's meeting with Andria at 14:00, so the
design must be short and buildable quickly.

**Benefit to the paper and to Andria:** Andria must understand, quickly and intuitively, how the cross-validation that
chose the prediction model samples its held-out cells, so she can judge the model choice and the methods text.

## What Chris asked for

"A graphical or pictorial explanation of the cross-validation sampling, something I can show her and talk through
verbally that will be intuitive to her quite quickly, so diagrams or graphics. It's just an explanatory tool; it needs
to be clear and concise."

## What it must explain (read the records; do not take this summary as given)

- Protocol 2 (`docs/cc/2026-11-06_cv_protocol_v2.md`): held-out sets chosen by how extreme a cell's land-cover mixture
  is (generalising to unseen mixtures), scored only on withheld cells within 250 km of a training cell; standard errors
  from resampling 5x5-degree blocks; the one-standard-error rule picks the simplest model close to the best.
- The far-cell check (`tools/check_cv_far_cells.R`, `docs/cc/2026-11-26_cv_spatial_folds_decisions.md`): cells 250 km or
  more from training, reported beside the choice, not choosing.
- Why: the hindcast needs albedo for past cover mixtures outside the modern range; spatial autocorrelation makes nearby
  held-out cells easy (the limitation Chris parked, memory note not in the repo: protocol 2 is not spatially blocked).
- The write-up draft: `docs/cc/2026-11-29_cv_method_writeup_draft.md`. The code: `R/cross_validation.R`,
  `R/cv_separation.R`, `tools/cross_validate_albedo.R`. Saved outputs of the protocol 2 run (untracked, list only):
  `/home/expert/Documents/contracting/Andria/paleo-RF-verify/1d31cfc/.rundirs/cv2-holdouts/output/cross_validation_v2/`.

## Deliver (short: at most about 700 words)

1. Three to five panels, each with one message in a plain sentence, in the order Chris would talk through them
   (e.g. cover-mixture space with the held-out extremes; a map of training, held-out-near and held-out-far cells for
   one month; the scoring and the one-standard-error choice). Say for each whether it is schematic or drawn from the
   real saved data, and which file and columns.
2. How it is produced: reuse first (existing plotting tools, `R/map_helpers.R`); otherwise one stand-alone figure
   script under `tools/plotting/`, R and ggplot as in the repo. Output PDF and PNG. Line estimate.
3. What the pictures must not claim (e.g. that the folds are spatially blocked).
4. A "Not worth doing" list.
