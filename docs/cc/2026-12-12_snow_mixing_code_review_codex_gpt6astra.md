# Snow mixing: Astra's code review (12 December 2026)

Codex gpt-6-astra, ultra effort, read only, of `git diff 74c243d 3434340`. Verbatim.

**Verdict.** No scientific implementation defect found; complete the agreed verification before merge.

**Benefit.** The change supplies explicit snow-weighted hindcast albedo for comparison with the all-days baseline.

**Hand check.** For ages 6000→4500:

- A: \(w=.25\), free \((.2,.3)\), snowy \((.7,.5)\) gives \((.325,.350)\).
- B: \(w=.5\), free \((.3,.2)\), snowy \((.7,.6)\) gives \((.50,.40)\).

Changes are +.025 and −.10; a kernel of −2 W/m² per .01 gives −5 and +20 W/m². Code agrees. Cover metadata remains unchanged; .2+.3+.5=1. Ordered identifiers, predictors and `iter` must match before mixing. Missing/night becomes weight 1; valid/night remains valid; other missing weights disappear at every age. July/August return snow-free products before opening snowy files.

Five raw-HDF spot checks matched the committed table. At (−170.5,63.5), August’s nine available-year means give .005353708942578321, matching CSV line 15 despite `night=TRUE`. The moved aggregation and map retain unfilled fractions.

**Findings.** No useful deletion or unapproved mechanism identified.

1. **Should-fix — [legacy spec:13](/home/expert/Documents/contracting/Andria/paleo-RF-wt/snow-mix/docs/cc/verification/2026-12-12_snow-mixing-legacy.R:13).** Its seed-1 anchor contains samples and summaries, but no point predictions. Consequently a PASS cannot establish the requested ordinary-path byte preservation for point outputs. Compare all twelve monthly point files and the merged file against `gate-legacy-full`. Approximately **+5/−0** lines.

2. **Should-fix — [test:35](/home/expert/Documents/contracting/Andria/paleo-RF-wt/snow-mix/tests/test_snow_mixing.R:35), [mixed spec:46](/home/expert/Documents/contracting/Andria/paleo-RF-wt/snow-mix/docs/cc/verification/2026-12-12_snow-mixing.R:46).** Intermediate tests assert means, while both sources have identical ±.05 departures; retrieval verification asserts retained identifiers only. Incorrect draw pairing or numerical retrieval weights could therefore escape those assertions. Add asymmetric draw/SD/quantile assertions and one numerical retrieval-weight assertion. Approximately **+6/−0** lines.

**What the proposed verification misses.** Both specs still specify `COMMIT`; the verifier rejects that placeholder. Pin the reviewed commit and execute them. Including those replacements, proposed corrections total approximately **+13/−2 = +11** lines, within approved verification.

Static tracing supports unchanged ordinary calculations and seed derivation. Historical configurations fill the new settings correctly. Scripts 7–10 require no missing calibration products. Hemlock comparisons skip mixed-run fits, use common finite support and report available cells.

**Questions for Chris or Andria.** None new.

**Not worth doing.** One candidate dropped: extra runtime source guards; no demonstrated defect warrants them.

**Not checked.** R execution, actual byte identity, complete table regeneration or rendered-map equality. Existing ice-advance behavior and available-month annual denominators remain unchanged.

Files read: packet/rules, README, changed files, scripts 7–10, supporting helpers, configurations, tests, anchors and source-run records; tools: read-only shell, GDAL/Python, JavaScript arithmetic and three delegated traces; no R or writes.