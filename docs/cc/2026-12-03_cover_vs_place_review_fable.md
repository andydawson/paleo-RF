# Cover versus place: Fable's review of Astra's answer

**What this is:** the adversarial review of `2026-12-03_cover_vs_place_answer_codex_gpt6astra.md`.
**Who wrote it:** Fable (Claude, science-reviewer role, read-only), 3 December 2026.

**Verdict.** Astra's framing and both its findings hold. Its build list should shrink, and it under-reads the saved results: they already answer half of Chris's third question, and show the planted-effect checks cannot answer the other half.

**Benefit.** Says what the saved evidence already shows about place taking cover's effect, and spares 45 to 65 lines repairing a diagnostic nothing uses.

**Hand check.**
- Astra's two-cell case recomputed: +0.010906 and +0.020109, area-weighted +0.017808, forcing -1.78 W/m² (cooling). Agrees with `cv_separation.R:109-113` and `8_radiative.R:99-105`.
- Concurvity (the overlap measure): when the block being explained has one column, mgcv's three versions of it are one number. `capacity.csv` shows exactly that: 5.2866e-28 three times at location size 12, likewise at 30, 100 and 500, identical in April and May. So the "cover" block held only the intercept. That confirms Astra's finding 1 from the saved file itself. My line of 6 November, "the linear-cover values are fine", was wrong.

**Useful deletions.**
1. Drop the concurvity correction (+45 to 65).
   - Nothing reads those columns, and protocol 2 gives them no role (`2026-11-06_cv_protocol_v2.md:164`).
   - Whether the paper needs the measure is already an open question for Andria (section 8, question 3). Record the linear values as invalid there (+2 lines).
   - If the tool is touched again, remove the six columns and their helper (`cv_separation.R:231-241, 256-273`, and tests; about -40, my count).
2. Drop the term-variance table from the minimum (+15 to 25). A large share for place is expected in spring (snow follows latitude) and is not a fault. In the hindcast all change comes from cover and ice. The useful measure is already saved: how the cover response moves as the location term changes.

**Findings.**
1. **Should-fix (advice, 0 lines): the planted checks never exercised the location term.**
   - `terms.csv`: in all 240 planted-truth fits of the chosen model and model 8, the location term used 2.0 to 8.1 effective degrees of freedom. In the real fits it uses 91 and about 410 (`capacity.csv`).
   - The planted place surface was a tilted plane (the added waves were not followed), so the term never had to work.
   - "12 of 12" shows a plane is not mistaken for cover. It does not test a location term as flexible as the real one, which is the brief's question.
2. **Should-fix (advice, 0 lines): the answer omits what the saved results show on validity.**
   - Too little location is shown, under a stipulated truth. With no cover effect planted, the no-location model invents -0.025 (April) and -0.018 (May) (`summaries.csv`). Its real-data values are -0.045 and -0.023, the same sign, which is consistent with place read as cover.
   - Too much location is not shown. The response does not shrink steadily (-0.024, -0.009, -0.002, then -0.036 at size 500), against a published guide of about +0.006 to +0.011 (review of 10 November, section 2.4). The 17 November record already says so.
3. **Should-fix (framing, 0 lines): two things are missing from "posed properly".**
   - The model allows one cover response for the whole continent each month. If cover's effect depends on snow, and snow on place, there is no single split to find. This is already open with Andria (section 8, questions 2 and 7).
   - Scale: cover's effect is learned only from cover differences closer together than the location term can follow (roughly 30-cell neighbourhoods at 91 degrees of freedom, 7 at 410). The paper for this is Paciorek (2010), already in the project's records; Astra cites only Hodges and Reich.
4. **Agree with Astra's finding 2.** `2026-11-26_cv_spatial_folds_decisions.md:30` says the buffered fits are not built; the brief (lines 25, 47) says they are to be. I found no later record.

**Recommended minimum.** No new code.
- Give Chris findings 1 and 2 in words.
- For "what has place learned", run one line on a saved fit, `plot(fit, select = 1, scheme = 2)`, and read it beside the snow maps proposed on 2 December.
- A map tool (+35 to 50, plausible) only if Andria is to see it.

**Not worth doing.**
- Spatial+ now (+150 to 250): published for a straight-line effect, unchecked for this beta model (Astra, 20 October), and one more number with nothing to judge it by.
- Corrected concurvity.
- Variance percentages.

**What the verification misses.** A planted truth in which the location term works as hard as in the real fits: a known cover effect planted on the model's own fitted place surface, then refitted. This is an addition (about +20 to 30 lines, one more truth's fits; seeds derived by name, so existing draws do not move). It would still assume one continental response.

**Questions for Chris.**
- Concurvity: record as invalid, remove, or correct? Meanwhile `capacity.csv` shows near-zero values labelled as cover's overlap with place.
- Buffered design: reopened or not? Meanwhile the record says not built.
- The planted truth above: build or not? Meanwhile no check can detect too much location.
- For Andria: nothing new. Astra's snow-target and analogue questions are already in her file (section 8, questions 4 and 5).

Nothing here authorises an addition.

**Not checked (limits).**
- No R was run; the one-line plot is untried; mgcv's source is unread (binary install).
- Literature is from memory, with no reference checker. The identities of Hodges and Reich, Dupont et al. 2022, Morris, Gao, Bright, Duveiller, and Betts and Ball match what I know. Dupont and Augustin's "basis columns" passage is unverified.
- Line counts are estimates.

**Paths.**
- /home/expert/Documents/contracting/Andria/paleo-RF-wt/cover-place/R/cv_separation.R
- /home/expert/Documents/contracting/Andria/paleo-RF-wt/cover-place/scripts/8_radiative.R
- /home/expert/Documents/contracting/Andria/paleo-RF-wt/cover-place/tests/test_cv_separation.R
- /home/expert/Documents/contracting/Andria/paleo-RF-wt/cover-place/docs/cc/2026-11-06_cv_protocol_v2.md
- /home/expert/Documents/contracting/Andria/paleo-RF-wt/cover-place/docs/cc/2026-11-06_cv2_code_review_fable.md
- /home/expert/Documents/contracting/Andria/paleo-RF-wt/cover-place/docs/cc/2026-11-10_cv_protocol_v2_results_review_fable.md
- /home/expert/Documents/contracting/Andria/paleo-RF-wt/cover-place/docs/cc/2026-11-17_contrast_results_codex_gpt6astra.md
- /home/expert/Documents/contracting/Andria/paleo-RF-wt/cover-place/docs/cc/2026-11-26_cv_spatial_folds_decisions.md
- /home/expert/Documents/contracting/Andria/paleo-RF-wt/cover-place/docs/cc/questions_for_andria_scientific_from_2026-10-20.md
- /home/expert/Documents/contracting/Andria/paleo-RF-verify/1d31cfc/.rundirs/cv2-holdouts/output/cross_validation_v2/separation/capacity.csv
- /home/expert/Documents/contracting/Andria/paleo-RF-verify/1d31cfc/.rundirs/cv2-holdouts/output/cross_validation_v2/separation/terms.csv
- /home/expert/Documents/contracting/Andria/paleo-RF-verify/1d31cfc/.rundirs/cv2-holdouts/output/cross_validation_v2/separation/summaries.csv
- Saved fits (six versions; April listing checked only): /home/expert/Documents/contracting/Andria/paleo-RF-verify/7c12534/.rundirs/cover-contrasts-full/

Files read: 34 (several in part); tool calls: 68.
