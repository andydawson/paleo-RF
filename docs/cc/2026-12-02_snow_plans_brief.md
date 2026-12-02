# Brief: plans for snow-extent maps and for the snowy/snow-free weighting (design only)

Given on 2 December 2026. Astra (Codex, `science-reviewer` role copied in, ultra effort) designs; Fable
(`science-reviewer`) reviews the design adversarially; then one reconciliation round. Nothing is built or run until
Chris approves. Chris's general rules on simplicity and architectural additions were included in each prompt.

**Benefit to the paper:** the hindcast albedo in snowy months would rest on a stated, data-based mix of the snowy and
snow-free calibrations, and Andria and Chris could see where and when snow matters.

## Why

At the meeting of 27 November (`docs/cc/2026-11-27_handover_to_laptop.md`, section "Meeting with Andria"), Andria and
Chris agreed: no snow covariate in the calibration, for lack of good data; Chris looks at snow (maps of snow extent, and
ideas from Andria's original snow code); Chris works out the weighting of the snowy and snow-free prediction models and
writes up the method. The snowy and snow-free calibrations exist so that the hindcast can be run under varied or
increased snow, not only modern snow.

Chris decided the weighting on 4 November (`docs/cc/2026-11-04_snow_mixing_decision.md`): mix the predictions of the
snow-free and snowy calibrations draw by draw, weighted by MOD10CM's monthly snow-cover fraction averaged over
2000-2009; July and August use the snow-free prediction alone. Still to settle: a minimum support per panel, the MOD10CM
download (listed for Chris's approval), and the shared MODIS snow detection. Nothing is built; MOD10CM is not downloaded.

A review of Andria's original snow code (29 November, summarised): it never produced a usable snow fraction and never
combined the two albedos; it is archived (`archive/`, see `archive/README.md`). Ideas judged worth reviving: (a) the
per-cell snowy shares already in `data/albedo_modis_cells.csv` (`*_share_snowy`) as a first modern snow-extent map and a
fallback weight (a share of retrievals, not of days or area; under-detects snow beneath canopy; same sensor as the
albedo); (b) past snow scenarios by relating modern snow to monthly temperature and shifting by a climate model's
temperature change (the committed past-cell climate tables are incomplete: slices indexed 1-10, not dated); (c)
GlobAlbedo's snow fraction as a cross-check (one year only). Not worth reviving: the water-balance model, the 75 mm
rule, gap filling to 375 km.

## Read

- The decision and its design: `docs/cc/2026-11-04_snow_mixing_decision.md`, `docs/cc/2026-11-04_snow_mixing_design_codex_gpt6astra.md`,
  `docs/cc/2026-10-29_refit_plan_decisions.md` (runs 2 and 7) and the refit runs log in `docs/cc/`.
- The code: `tools/prepare_bluesky_albedo.R` (the snow flag and shares), `config.R` (albedo statistic and version),
  `R/preparation.R`, scripts 6, 7, 7a and 10, `R/paths.R`; `data/albedo_modis_cells.csv` (columns only) and its provenance.
- `docs/cc/2026-11-29_methods_draft_from_code.md` (the snow points marked open), `docs/cc/questions_for_andria_scientific.md`,
  `CONTRIBUTING.md`, `AGENTS.md`.

## Deliver

1. **Snow-extent maps.** One recommended plan: which maps (months, periods, modern and past), from which data, made by
   what (reuse first; a stand-alone figure script only if nothing existing can do it), what they can and cannot show.
2. **The weighting, as built.** How Chris's 4 November decision would be implemented: where the weights are made and
   where they enter (which script reads them, which outputs change), the draw-by-draw mixing, July and August, the
   minimum-support rule to propose, and how it is verified with `tools/verify_change.R`.
3. **Past snow.** How the weights apply to past slices: held at modern values, or varied as scenarios. If scenarios,
   the simplest defensible scheme and its published precedent from this domain (albedo, land cover, palaeoclimate);
   name the data it needs and whether that data is in the repository.
4. **The MOD10CM download** as Chris must approve it: product and version, the files (count and naming), where they go,
   and what is not yet known (sizes are looked up separately; no web search here).
5. **Line count** for each part, +added / -removed = net, covering code, tests and documents; every architectural
   addition named separately (new script, option, setting, check, document type).
6. **Questions** only Chris or Andria can decide, each answerable on its own; and a **Not worth doing** section.

Plain words, no time estimates (measured runtimes are fine). Findings and claims carry file and line.
