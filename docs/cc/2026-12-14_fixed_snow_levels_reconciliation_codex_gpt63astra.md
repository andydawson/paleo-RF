**Verdict.** Build only the approved `all_snowy` endpoint. Withdraw my April selector. Derive uniform intermediate levels from finished runs.

**Benefit.** The paper can show how vegetation forcing depends on assumed snow cover, separately from the effect on ice retreat.

**Hand check.** April, glacier albedo .68, ice fraction .50→.25, kernel −1 W/m² per .01 albedo. Snow-free albedo .20→.22 gives (vegetation, ice) = (−1, 11.5). Snowy .50→.48 gives (1, 5). At w=.25, albedo .275→.285 gives (−.5, 9.875), exactly the weighted parts. With a second equal-area cell unchanged, mean total is 4.6875 W/m². Code agrees (`R/differences.R:143–158`, `scripts/8_radiative.R:111–114`).

## Findings — reconciliation

1. **AGREE.** Hold April, avoiding 100 proposed lines. Fixed weights commute with draw means and consecutive differences. Both ice splits, threshold classifications and readvance adjustments preserve the identity because ice fractions and glacier albedo are independent of snow weights (`R/snow_mixing.R:46–57`, `R/differences.R:47–64,143–174`). April requires cellwise arithmetic. Fable’s −0.05 regional estimate remains approximate.

2. **AGREE.** Let F, M, A denote twelve-month snow-free, modern and `all_snowy`. For \(0≤k≤1\),

   - \(w+k(1-w)\) gives \((1-k)M+kA\).
   - \((1-k)w\) gives \((1-k)M+kF\).

   July and August always stay free. Identical rows, areas and missingness preserve complete-pair sums, valid-month denominators and regional/global normalisation (`R/forcing_periods.R:45–54`, script 9:170–179, `R/forcing_breakdown.R:40–51`). Equal area alone proves insufficient. CACK January at 70–74°N divides by nine versus eleven months in snowy versus modern (`forcing_by_month_latitude.csv:7`). Never blend SDs or quantiles.

3. **AGREE count, DISAGREE fix.** All 26 November omissions are at 78.5°N (`data/snow_mod10cm_cells.csv:11867–29903`). Keep `weights$value = 1` as explicitly approved (brief:61–62). Predictions differ in coverage, forcing excludes them (`config.R:118`, script 8:95–97). No extra code.

4. **AGREE.** [Brown and Robinson (2011)](https://doi.org/10.5194/tc-5-219-2011) supports April sensitivity. [MOD10CM](https://doi.org/10.5067/MODIS/MOD10CM.061) supplies modern extent. Neither establishes Holocene direction or magnitude. Intermediate levels are judgement.

5. **AGREE.** Recounted northeast snowy cells out of 83, April 61, May 7, June 0, September 0, October 6, November 42 (`data/albedo_modis_cells.csv:7682–12217`). A−M annual +.0188 conceals June +1.27, September +1.00 and October −2.10 W/m² (`hemlock_by_month_and_run.csv:10–55`). Disclose extrapolation at every upward level.

6. **AGREE, period-specific.** At 8–10 ka, F→M global-equivalent ice changes −.07333 versus vegetation +.00425 W/m² (`forcing_by_period_variant_sensitivity.csv:28,35`). Reconstructed HadGEM3 totals F/M/A are .260/.191/.146. At 4–6 ka .0090/.0063/.0124 demonstrate no bracketing (snowy breakdown:1022–1081,1142–1201, free:1262–1273,1406–1417).

7. **AGREE checks, DISAGREE printer.** Verify matched forcing keys, areas, missingness, ten snowy and two free months, and modern row identities across forcing columns. Anchors establish preservation only.

## Minimal plan

Only architectural addition, approved `all_snowy` **+6/−3**.

- `scripts/6_prediction_model.R` +3/−1, `R/config_schema.R` and `config.R` each +1/−1, `tests/test_config.R` +1/−0.
- `README.md` +1/−1, methods draft +2, migration changelog +4.
- `docs/cc/verification/` dated endpoint spec +40, report +54.

Total approximately **+107/−4 = +103**.

Run `tools/verify_change.R`, scripts 6–10 including 7a, saved 100 draws, seed 1549466984, no refits or stream changes. Reuse `85057e2`, `c0c8f13`, all-days `50649fb` and `compare_hemlock_snow.R --fill-missing`.

Manually average matching script 9 vegetation, ice and total CSV entries for half-steps. Script 10 supplies combined monthly breakdowns. No new code.

**Questions for Chris**

- Use half-steps or another k?
- Report annual extremes alongside monthly support, or monthly results alone?
- Commission a separate April sensitivity, or defer?

**Not worth doing.** Blend setting, tool, ramp or April guard.

**Not checked.** Binary row identities, execution, historical validity.

Files read and tools used — rules, packet, methods, questions, configs, scripts, helpers, tests, verification records and saved CSVs. Read-only shell, web and three independent checks.