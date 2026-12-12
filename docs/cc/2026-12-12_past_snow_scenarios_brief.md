# Brief: past-snow scenarios for the snow mixing (design only)

Given on 12 December 2026 by the main Claude session at Chris's request. Astra (Codex, ultra effort, `science-reviewer`
role copied in) designs; Fable (`science-reviewer`) reviews adversarially; one reconciliation round; Chris approves any
additions with files and lines. Nothing is built or run in this round.

**Benefit to the paper:** the hindcast albedo can then reflect plausible past snow cover, not only today's, which is
the purpose Chris gave the snowy and snow-free calibrations (5 November and 3 December 2026): estimates of
vegetation-associated albedo change under varied or increased past snow.

## Where things stand

- Merged into `chris-dev` on 12 December 2026 (a14819e): script 6 mixes two saved runs' predictions,
  (1 - w) x snow-free + w x snowy, per cell, month and draw (`R/snow_mixing.R`, `scripts/6_prediction_model.R`), with
  weights from `analysis$prediction$snow_weights` = 'none' | 'mod10cm' | 'retrieval_share'. The weights do not vary with
  age: every slice uses today's weights. July and August use the snow-free run.
- The design records say a scenario should be "just another weight table" (Fable, 2 December review, line 257) and
  that the simplest evidenced route is dated monthly climate-model snow-cover fractions in the same equation
  (`2026-12-02_snow_plans_design_codex_gpt6astra.md` lines 150-175; Ghimire et al. 2014 section 2.3). A temperature
  regression of modern snow was judged not worth building then (same file). Andria's old climate tables
  (`tmax_GCM.csv` and others) are indexed 1-10, not dated (`archive/README.md`).
- Data on disk, read-only: `data/mod10cm/061/` (MOD10CM 2000-2009), `data/era5/` (ERA5 snow and climate, 12 GB,
  contents not yet inspected), `data/nadi1/` (NADI-1 ice reconstruction), and whatever climate-model fields the
  pipeline already uses for the forcing (find them; say what each holds).

## Read

- `~/.claude/CLAUDE.md` "Simplicity and architecture" (copied below), `AGENTS.md`, `CONTRIBUTING.md`.
- `docs/cc/2026-12-12_snow_mixing_build_brief.md` and the records it lists; `docs/cc/2026-12-02_snow_plans_*`;
  `R/snow_mixing.R`, `tools/prepare_snow_weights.R`, `scripts/6_prediction_model.R`, `R/config_schema.R`, `config.R`;
  scripts 7, 8 and 10 for how slices and ages flow; `docs/cc/questions_for_andria_scientific_from_2026-10-20.md`.

## Deliver

1. **The candidates**, each in a few lines with what data it needs, whether that data is here, and published precedent
   from this domain (albedo, land cover, palaeoclimate), checked, with DOI: (a) dated climate-model snow-cover fractions
   per slice; (b) simple bounding scenarios built from today's MOD10CM weights (for example all-snowy and snow-free
   months, or a longer snow season); (c) anything tied to NADI-1 ice near the ice margins; (d) any other you find better.
   Say which gives the paper the most for the least, and what each can and cannot claim.
2. **The minimal build for the recommended one**: weights that vary by slice (age) as well as cell and month. Reuse
   `mix_snow_predictions()` and the script 6 branch; say exactly what changes (for example a weights table with an age
   column, or one table per scenario), with the smallest settings change. No scenario registry or framework.
3. **The first check**: what run, compared with what (the modern-weights mixed run at
   `paleo-RF-verify/c0c8f13/.rundirs/snow-mixing` and the all-days baseline at
   `paleo-RF-verify/50649fb/.rundirs/full-run-dalton`), using the existing comparison tools.
4. **Files and lines**, +added / -removed per file (code, tests, specs, documents), every architectural addition named
   separately with its own count.
5. **Questions** only Chris or Andria can decide (above all: which source of past snow is acceptable), each answerable
   on its own; and **Not worth doing**.

Plain words, no time estimates. Findings carry file and line.
