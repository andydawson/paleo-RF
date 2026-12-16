**Verdict.** Do not build the ramp: it writes a prescribed snow change into every "vegetation" number. Snow held fixed over age answers the question.

**Benefit.** Ramp: none; its end points set its result. Fixed levels: how far the vegetation forcing depends on snow.

**Hand check.** Per pair the code reports vegetation change at the pair's mean weight + weight change x (snowy minus snow-free albedo). One cell, 5000 to 4500 BP, modern weight 0.2, ramp weights 0.546 and 0.511; snow-free 0.12 to 0.13, snowy 0.30 to 0.34. Mixed change +0.0190 = +0.0259 vegetation - 0.0068 snow (`R/snow_mixing.R:52`, `R/differences.R:143` agree). Astra's arithmetic (design line 26) is right: 23 W m-2 from unchanged cover.

**Deletions first**
1. **Blocker: the ramp itself (+219/-5 and the CSV).** It defeats the purpose. Where today's weight is 0, with an assumed snowy-minus-snow-free contrast of 0.25, each 500-year step darkens by 0.011: +1.1 W m-2 at -1 per 0.01. The baseline vegetation part is -0.14 to +0.11 W m-2 per period (`docs/cc/2026-12-03_full_runs_ice_comparison.md:78-84`); my estimate, not computed, is a snow term about ten times that in most periods. Tables, figures and the hemlock tool would still call it vegetation (`scripts/9_forcing_barplot.R:233-240`). The checked papers keep snow the same at both dates (`docs/cc/2026-10-29_refit_references_claims_check_part2.md:106,160`; Boisier 2013, `docs/cc/2026-11-10_precedent_methods_report.md:87`; Astra's advice, `docs/cc/2026-10-15_snow_and_water_masking_codex_gpt6astra.md:116`). Fix: weights fixed over age. Each forcing row is then (1 - w) x snow-free row + w x snowy row. No snow (Barnes and Roy, section 4.5), modern snow and snow in ten months are three finished runs; levels between are exact blends of their rows.
2. **If the ramp stays anyway:** drop the 861,001-line CSV (25 copies of the existing table), with its provenance, catalogue entry, tool change and age matching. Both inputs are already inside `mix_product`; one line after `R/snow_mixing.R:50`, plus an argument: `if (snowier) w = w + (free$year - 50) / 11450 * (1 - w)`. About +13 lines of code and tests, not +51. Astra's sums and matching are correct; the matching is not minimal.

**Findings**
3. **Should-fix; no lines.** Snowier weights lean on the snowy model where it had no data: of 83 northeast cells, none in June or September, 7 in May (`docs/cc/2026-11-01_refit_runs_log.md:226-231`). The ramp gives those months about half weight at 6 ka. The all-snowy run shares this: read it by month.
4. **Should-fix; no code.** Nothing in `data/` holds past snow. The design omits the HadCM3 runs of Hopcroft et al. 2026, Andria a coauthor, on her question list since 15 October (`docs/cc/questions_for_andria_general.md:87-88`; 10 ka only). TraCE's snow fraction was located that day (Astra's 15 October review, line 128). Citations match the stored passages and support constant snow only.

**Verification.** Drop the age-repeated run (needs an uncosted table) and telescoping (true for any weights; `tools/compare_hemlock_snow.R:92-102`). For the ramp: 50 BP must equal the modern mixed run and 11,500 BP the snowy run; print the snow term beside the vegetation term before scripts 7 and 7a. No random stream moves.

**Questions**
- Chris: fixed levels (constant over age; no build), the ramp, or wait for model snow? Meanwhile weights are modern.
- Chris: annual totals at full snow need the snow-free July and August: one settings value, about +6/-3 (`scripts/6_prediction_model.R`, `R/config_schema.R`, `config.R`, `tests/test_config.R`), or compare by month, no code?
- Chris: ask the HadCM3 authors for monthly snow now?

**Not worth doing.** Astra's four; a vegetation/snow split in `R/differences.R` yet; a new question for Andria (open already, `docs/cc/questions_for_andria_scientific_from_2026-10-20.md:130-132,371-373`).

**Limits.** Run folders by header only; papers not re-read; archive facts from 15 October records.

Files read: 46; tool calls: 90.

*(Fable, science-reviewer role, 12 December 2026; saved verbatim by the main session.)*
