# Brief: review of the methods draft's wording against the code

Given on 2 December 2026, the same packet to Fable (`science-reviewer`) and to Astra (Codex, that role copied in, ultra
effort). Each reviews independently, then one reconciliation round, as the `methods-from-code` skill requires
(`.claude/skills/methods-from-code/SKILL.md`, "Write and review"). Read only. Chris's general rules on simplicity and
architectural additions were included in each prompt.

**Benefit to the paper:** Chris drafts the paper's methods section from these bullets; each must say exactly what the
code does, no more.

## The packet (frozen)

- The draft: `docs/cc/2026-11-29_methods_draft_from_code.md`, written by an agent from the code at chris-dev `eb2f2e0`.
- The code at chris-dev `50649fb`. Since `eb2f2e0`: the far-cell check (`tools/check_cv_far_cells.R`) was merged, and the
  default prediction model in `config.R` became `loc100_linear` (it was model 8; the draft notes the discrepancy).
- The evidence it cites: `config.R`, `configs/legacy_config.R`, `R/`, `scripts/`, `tools/`, `docs/cc/verification/`,
  `docs/cc/changelog_single_config_migration.md`, `docs/cc/questions_for_andria_scientific.md`, and the cross-validation
  records (`docs/cc/2026-11-06_cv_protocol_v2.md`, `docs/cc/2026-11-26_cv_spatial_folds_decisions.md`).

## Check each bullet

1. Does the cited file and line say what the bullet says? Wrong or stale citations, with the right ones.
2. Overclaims: a configured operation stated as run, an option stated as the default, a rationale with no recorded
   decision or source behind it, a number without its evidence.
3. Arithmetic, units, signs and stochastic behaviour stated wrongly (draws, seeds, kernels, forcing signs, slice
   differences, the two split rules at an ice advance, the snowy and snow-free calibrations).
4. Gaps: a step of the pipeline from input to forcing that has no bullet, or an open point not marked [open].
5. Wording Andria would misread: shorthand, internal ids, jargon without a gloss.

Findings carry the draft's section and line, the code's file and line, the consequence, and the corrected wording.
Useful deletions first; a "Not worth doing" section; plain words; no time estimates.
