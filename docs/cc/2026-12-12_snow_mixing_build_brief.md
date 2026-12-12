# Brief: build the snowy/snow-free mixing in script 6 (design refresh, then build)

Given on 12 December 2026 by the main Claude session. Astra (Codex, ultra effort, `science-reviewer` role copied in)
refreshes the design; Fable (`science-reviewer`) reviews it adversarially; one reconciliation round; Chris approves
the additions with files and lines; then Sol (Codex, ultra effort) implements; `tools/verify_change.R` verifies.

**Benefit to the paper:** the hindcast albedo in snowy months rests on a stated mix of the snowy and snow-free
calibrations instead of an all-days fit, and the same code later runs past-snow scenarios by changing only the weights.
The first mixed run is compared with the all-days baseline (Chris's question, 12 December: does a modern-snow mix give
results like the baseline's?).

## Decisions on record

- 4 November (`docs/cc/2026-11-04_snow_mixing_decision.md`): mix the snow-free and snowy predictions draw by draw,
  weight x snowy + (1 - weight) x snow-free, per cell and month; July and August use the snow-free prediction alone.
- 5 November and 3 December: the purpose is past-snow scenarios; modern weights are one setting and a consistency check,
  not the goal.
- 3 December: the MOD10CM recipe (percent 0-100 valid, every other code missing; plain mean of valid 0.05-degree
  sub-cells per cell, year and month, then the equal mean over 2000-2009 years with a value), as implemented in
  `tools/plotting/plot_snow_weights.R` (merged). MOD10CM is downloaded (`data/mod10cm/061/`).
- 3-4 December: snowy and snow-free calibrations of the chosen model `loc100_linear` were fitted and run through the
  pipeline (`docs/cc/verification/2026-12-03_loc100-snow*` and `2026-12-04_loc100-snow*-full_report.md`).

**Chris, 12 December 2026:**
1. **Where:** in script 6, through one shared function in `R/`; settings name the two source runs and the weights, so
   the mixed albedo flows through scripts 7 to 10, and scenarios later only swap the weights.
2. **Weights:** both sources selectable — MOD10CM snow-cover fraction and the snowy share of albedo retrievals already
   in the cell table (`<version>_share_snowy`) — but "keep the design very minimal and streamlined; it doesn't need lots
   of checks or bloat. Simply switching."
3. **No MOD10CM value:** where MOD10CM marks polar night, use the snowy prediction (weight 1); other missing values drop
   that cell-month. (The design must say what the same rule means for the retrieval share, which has no night code and
   is missing for about half the cells in December, and keep it minimal.)
4. **Build:** refresh the design (Astra), review (Fable), reconcile, Chris approves additions; Sol implements at ultra
   effort.

## Read

- The 2 December plan, to update rather than restart: `docs/cc/2026-12-02_snow_plans_brief.md`,
  `2026-12-02_snow_plans_design_codex_gpt6astra.md`, `2026-12-02_snow_plans_review_fable.md`,
  `2026-12-02_snow_plans_reconciliation_codex_gpt6astra.md`, `2026-12-02_snow_plans_reconciliation_fable.md`.
- `docs/cc/2026-11-04_snow_mixing_decision.md`, `docs/cc/2026-11-04_snow_mixing_design_codex_gpt6astra.md`.
- Code: `scripts/6_prediction_model.R`, scripts 7, 7a, 8, 10; `R/preparation.R` (`column_by_month()`), `R/paths.R`,
  `R/run_manifest.R`, `R/config.R`, `R/config_schema.R`, `config.R`; `tools/plotting/plot_snow_weights.R` (the MOD10CM
  reader to move into `R/` and reuse, not duplicate); `tools/compare_hemlock_snow.R` and `R/hindcast_comparison.R`
  (the existing comparison of all-days, snowy and snow-free runs); `tools/prepare_bluesky_albedo.R` (the snowy share).
- Runs (read only), all `loc100_linear`, seed 1549466984, under `/home/expert/Documents/contracting/Andria/paleo-RF-verify/`:
  all days `50649fb/.rundirs/full-run-dalton`; snowy `85057e2/.rundirs/loc100-snowy-full` (no July/August);
  snow-free `85057e2/.rundirs/loc100-snowfree-full`.
- `AGENTS.md`, `CONTRIBUTING.md`, `docs/cc/verification/README.md`.

## Deliver (design only; nothing built or run)

1. The small functions in `R/` (reuse first: the MOD10CM aggregation moves out of the map tool so both use it), the
   script 6 branch, and the settings (how "simply switching" the weight source is expressed in `config.R`).
2. Draw-by-draw mixing; July and August; the night rule for MOD10CM and its minimal counterpart for the retrieval
   share; where the weights table comes from (built once by a function, or computed in the run) with the least code.
3. The first verification: a mixed run with MOD10CM weights through scripts 6 to 10 (no refits: the source runs'
   saved fits and predictions), and the comparison with the all-days baseline on the hemlock decline and the forcing,
   reusing `tools/compare_hemlock_snow.R` / `R/hindcast_comparison.R` functions; end-point checks (weight 0 and 1
   reproduce the snow-free and snowy predictions).
4. Files, and +added / -removed lines per file (code, tests, spec, documents). Every architectural addition named
   separately with its own line count, so Chris can approve each. Keep checks to what the decisions need.
5. Questions only Chris or Andria can decide; Not worth doing.

## Decisions after the design reconciliation, 12 December 2026 (Chris)

Design: `2026-12-12_snow_mixing_design_codex_gpt6astra.md`, Fable's review `2026-12-12_snow_mixing_design_review_fable.md`,
final agreed design in `2026-12-12_snow_mixing_reconciliation_codex_gpt6astra.md` ("Final minimal design").
- **Core build approved** (about +159/-37): `R/snow_mixing.R` with `mod10cm_weights()` (moved from the map tool, which
  calls it) and `mix_snow_predictions()`; settings `snow_weights = 'none' | 'mod10cm' | 'retrieval_share'`,
  `snow_free_run`, `snowy_run`; a short script 6 branch; ordered-row identity stop; July/August snow-free; night rule:
  weight 1 only where the final MOD10CM value is missing and a contributing value was night (211).
- **Committed weights table approved** (about +26 plus data): `tools/prepare_snow_weights.R` builds
  `data/snow_mod10cm_cells.csv` once, with provenance and a catalogue entry; raw `data/mod10cm/` stays uncommitted.
- **Retrieval-share gaps:** drop those cell-months; comparisons on common cell-months, coverage reported.
- **Hemlock comparison extended** (about +37/-12): `tools/compare_hemlock_snow.R` takes an optional, labelled mixed run.

## Decisions after the code reviews, 12 December 2026 (Chris)

Reviews: `2026-12-12_snow_mixing_code_review_codex_gpt6astra.md`, `2026-12-12_snow_mixing_code_review_fable.md`;
reconciliation `2026-12-12_snow_mixing_code_reconciliation.md`.
- **Fix list approved** (about +26 net, plus 48 data rows): weights table from the hindcast's 2,870 cells; base-R
  matching instead of vctrs; remove the hemlock tool's empty-month checks; restore `rep(month)` in script 6; drop the
  provenance catalogue row; tighter tests and specs (full-cell coverage, retrieval route through script 6, forcing
  against the baseline on common cells, point-output hashes, asymmetric draws); methods draft and changelog updated.
- **Night rule kept** as approved (weight 1 only where missing and night-coded).
- **Retrieval-share gaps:** keep the drop rule; annual values use the months available, coverage reported.
- **Old saved settings in the hemlock tool:** reuse `--fill-missing`, as the other comparison tools do.
