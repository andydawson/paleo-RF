**Verdict.** Approve the arithmetic at `6d8fcf7`, subject to corrected verification and disclosures.

**Benefit.** One additional run measures how assumed snow affects vegetation and ice-retreat forcing separately.

**Hand check.** Opus’s ice-free example gives −3, +7.5 and −0.375 W/m² for snow-free, fully snowy and modern. With ice retreating from .50 to .25 and glacier albedo .68, the respective ice parts are +17.25, +4.875 and +14.15625. Both parts blend correctly (`R/differences.R:143–149`).

**Deletions first.** DISAGREE with deleting `tests/test_config.R:188`. Lines 164 and 167 exercise different selectors. Line 188 distinguishes the valid calibration statistic `snowy` from the invalid prediction setting (`R/config_schema.R:162,175`). Delete the spec’s duplicate key functions instead, reusing `R/hindcast_comparison.R:20`.

**Findings**

1. **AGREE, should-fix.** `data/albedo_modis_cells.csv:1370–4333` confirms 0/247 snowy values in June and September, 48/247 in January at 27–35°N. Across the ten relevant months, 12,118/28,660 table entries lack snowy albedo. Absence alone does not establish extrapolation. Northeast counts 7, 0, 0, 6, 42 are correct. Retain November as context.
2. **AGREE, period-specific.** Both runs’ `forcing_by_period_variant_sensitivity.csv:28,35` confirm HadGEM3 global-equivalent changes of −0.07333 ice versus +0.00425 vegetation W/m² at 8–10 ka. At 0.05–0.5 ka ice is unchanged (`:23,30`). Explain exposure at `R/differences.R:145`.
3. **AGREE.** Brief `:61–64` lacks the December 16 qualification recorded in `266c968` and changelog `:2313–15`. No verbatim Chris quotation found.
4. **DISAGREE.** Methods `:99` now cites the correct ranges. Correct `:111,118` to script 6 `:44–46,60–64` and `:84–94`.

**Verification.** AGREE with (a)–(d), DISAGREE that `setequal` suffices. Compare sorted prediction keys against `c0c8f13` to preserve multiplicity. Its weights and summary hashes match. Removing `:28–30` alone leaves `dropped` undefined at `:31`. Compare points and all summary columns. At `:35,48–52` derive forcing columns from modern, require one-to-one keys, matching areas and availability. Replace both `COMMIT` placeholders. Legacy checks cover `none` only. No new draws.

**Estimated edits** — methods +4/−3, changelog +2/−2, past-snow brief +1, scientific questions +1, all-snowy spec +21/−22, legacy spec +1/−1. **Total +30/−28.**

**UNRESOLVED — Andria.** Report whole-domain extremes or locally supported months only? Retain approved weights meanwhile.

**Not worth doing.** Refits or new selectors.

**Not checked.** Execution or binary row identities.

Files and calls — rules, reviews, briefs, contract, configs, scripts, helpers, tests, specs, CSVs and manifests. Read-only shell inspection and two independent checks. No R or writes.