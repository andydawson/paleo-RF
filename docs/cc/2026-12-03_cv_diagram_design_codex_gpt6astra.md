**Verdict.** Build four panels on one landscape page, using the same April `d2` example for the triangle and map.

**Benefit.** Andria can see which cells chose the model, why those cells resemble the hindcast’s task, and what the separate distance check establishes.

**Findings / panel design.** Saved filenames below refer to the output directory in the brief.

1. **“We withhold extreme modern cover mixtures to imitate prediction beyond the training range.”**  
   **Real data:** a cover triangle with labelled corners, faint full-modern boundary, bold remaining-training boundary and highlighted withheld cells. Use the run’s `data/calibration_modern_lct_interp_bluesky.RDS` (`x,y,OL,ET,ST,apr,elev`), joined by coordinates to `holdouts.rds$membership$d2`; retain April’s `complete_rows()`. Take the direction arrow from `directions.csv` (`direction,angle`) and the percentile label from `feasibility.csv` (`holdout,month,cut`). Caption: three directional holdouts, repeated across twelve months; holdouts can overlap. Explain that past mixtures can lie beyond the **full** modern boundary; withheld modern mixtures lie beyond the **remaining** training boundary.

2. **“Nearby withheld cells choose the model; distant withheld cells provide a separate check.”**  
   **Real data:** map exactly the same cells. Training cells grey; withheld cells under 250 km orange; those at least 250 km purple. Use `validation_cells.csv` (`holdout,month,x,y,km,selected`), retaining saved distances. Mark nearby cells excluded from selection with hollow symbols. Training cells come from panel 1, not from the validation table. Direct labels explain orange feeds selection and purple feeds the separate check. Do not draw geographic exclusion buffers.

3. **“We weight prediction errors toward the past mixtures, then resample geographic blocks to estimate uncertainty.”**  
   **Schematic:** two short pictorial rows. First: squared errors → equal averaging within month × own departure direction × cover-distance band → historical target weighting. State that target weights use area × ice-free fraction, with equal month/slice weighting before restricting to outside mixtures. Second: labelled 5° × 5° block cards sampled with replacement, including a repeated card; “1,000 resamples; each block keeps all months and holdout appearances; identical draws for every model.” Schematic cards require no saved observations.

4. **“Choose the fewest coefficients among models within one paired standard error of the best.”**  
   **Real data:** candidate rows ordered by coefficient count, plotting excess MSE with ± one paired SE and a zero reference line. Use `scores.csv` (`model,difference,se_difference,coefficients,eligible,comparable,chosen`). Mark ineligible candidates without invented scores; highlight the saved choice. The draft reports that the winner alone qualified: do not illustrate a simpler, worse-scoring model replacing it.

**Production.** One `tools/plotting/plot_cv_sampling.R`, ggplot2 and patchwork. Reuse `cover_triangle_xy()`, `training_hull()`, `membership_for()`, `complete_rows()`, and `R/map_helpers.R`; follow `plot_training_support.R` for layout. Export `figures/diagnostics/cv_sampling.pdf` and `.png`. Estimated additions: 180 script + 30 verification-spec + 25 README/changelog/report lines; approximately **+235/−0, net 235**. No new scientific method or architectural mechanism is proposed.

**Hand check.** Two nearby cells in different groups have albedo errors 0.02 and 0.06, with target weights ¾ and ¼. MSE = ¾×0.0004 + ¼×0.0036 = **0.0012**. Move the second to exactly 250 km: represented weight becomes ¾ and selection MSE **0.0004**. This agrees with `R/cross_validation.R:31–33,207–239`.

**What verification misses.** Anchors cannot establish pictorial accuracy. Through `tools/verify_change.R`, compare plotted counts with saved feasibility counts, check monthly training membership and choice markings, then inspect both exports for readable labels. Plotting requires no random draws.

**What pictures must not claim.** Spatially blocked selection, removed spatial autocorrelation, independent validation, demonstrated historical accuracy, or a pure distance effect from comparing near and far scores.

**Questions for Chris or Andria.** None needed for this explanatory figure.

**Not worth doing.** Twelve monthly maps, interactive controls, refitting, fresh bootstraps, recovery/kernel panels, or a plotting framework.

**Not checked.** Saved numerical rows, RDS contents, input availability beyond the listed outputs, literature verification or rendered figures; no execution or writes.

Files read: project rules/README; brief, protocol, decisions, draft, contract and question records; CV/support/map/configuration code, plotting scripts and relevant tests/specs; eight CSV headers. Tool calls: 13 exec wrappers, 28 read-only shell calls, two delegations and two messages.