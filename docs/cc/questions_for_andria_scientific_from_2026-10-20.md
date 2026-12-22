# Open questions for Andria: scientific and technical (from 20 October 2026)

Maintained by Chris with Claude Code; kept current as work proceeds (see
AGENTS.md). This file holds the scientific questions raised **from
20 October 2026 onwards**. The earlier questions are in
`questions_for_andria_scientific.md`, which is frozen as of that date: its
content went into the Word document Chris shared with Andria on Google
Drive, and her answers are being collected there. Keeping the new
questions in a separate file lets Chris copy them across by hand.

Each entry says what we found, why it matters, what we propose to check,
and what we need from you.

## 1. The model predicts a darker surface where hemlock collapsed (northeast, 6 to 4 ka)

*Raised on the 19 October call (Chris: check against figure 4a of the
Climate of the Past paper, Dawson et al. 2025); analysis 20 October.*

**What we found.** In the northeastern US and southeastern Canada (box
80-66°W, 40-48°N, the region of figure 4a), the land-cover reconstruction
shows evergreen cover falling from 0.40 at 6 ka to 0.23 at 4 ka, and
summergreen rising from 0.54 to 0.71: the hemlock decline. Replacing
conifers with deciduous trees would normally make the surface brighter,
especially over spring snow, which should give cooling. Instead the
calibration model predicts a darker surface in almost every month, by up
to 0.09 in April and May, so our 4-6 ka bar shows warming in that region
(18 October headline run, partial ice, HadGEM3 kernel). Eastern Canada
shows the same pattern where evergreen cover expanded.

**Why it matters.** The predicted values look implausible. At 4 ka the
median May albedo in the box is 0.068 and some cells reach 0.040, while
the satellite albedo today in the same cells is 0.116. If the model is
wrong here, the sign of a regional signal your paper highlights is wrong
in our forcing, and the same may happen wherever the past cover mix lies
outside the range of today's mixes.

**Possible causes (not yet confirmed).**
- The cover term is confounded with location: in the box, evergreen share rises
  northwards with latitude, so the fitted cover surface can take a steep slope that the
  location term offsets today but not when the cover changes in the past.
- The model is extrapolating: past cover mixes in this region lie outside
  the mixes it was fitted on today, and the fitted smooth bends the wrong
  way there.
- Water in the calibration albedo: lakes and coastline mixed into your
  0.25° albedo raster may have taught the model that some cover mixes are
  very dark.

**Further evidence (20 October, same run).**
- The forcing in the box is vegetation only after 9.5 ka; the ice part is zero there in
  every period from 8 ka onwards.
- The forcing follows the evergreen curve with no lag. Evergreen falls from 6 to 4.5 ka
  (0.40 to 0.22), giving warming (+5.2 W/m2 over the box for 4-6 ka). It then recovers
  from 4 to 0.5 ka (0.23 to 0.37), giving cooling (-2.9 for 2-4 ka, -1.7 for 0.5-2 ka).
  The cooling after 4 ka is the same effect in reverse.
- At a fixed place in the box, the May model gives albedo 0.06 for 10% evergreen and
  0.49 for 60% evergreen (open land fixed at 6%). Both ends are implausible for forest.
- Today's data in the box cannot tell which way evergreen cover moves the albedo. Across the
  83 box cells, May albedo falls as evergreen share rises (correlation -0.63), but evergreen
  share rises almost in step with latitude there (correlation 0.92), and albedo also falls
  northwards. With latitude held fixed, the evergreen effect is close to zero (+0.003, standard
  error 0.003, per 0.1 of evergreen share), so these cells cannot sign it. The link between
  evergreen share and latitude is local: across all 2,792 fitting cells its correlation is
  0.06. So the location term and the cover term can trade off against each other here, a
  known difficulty in spatial regression (spatial confounding; Hodges and Reich 2010,
  Paciorek 2010), related to the question in the earlier file on the spatial term absorbing
  the cover effect. *(Corrected 28 October: this bullet first said the fitting data "point
  the other way", taking the correlation of -0.63 as the evergreen effect; with latitude held
  fixed they do not.)*
- The 4.5 ka cover mixes lie outside the mixes the model was fitted on: the median distance
  to the nearest modern mix is 0.12 in cover fraction, against 0.04 at 6 ka.
- Checked for May with the selected model only; other months are not yet checked.

**Three checks, 20 October (fits the hindcast uses).**
- *No modern counterpart for most of the Holocene.* On the cover triangle, nearly every box cell
  lies outside the range of all of today's North American cover mixes from 1 ka to 8 ka (99% at
  1 ka, 100% at 4.5 ka, 98% at 6 ka; 15% at 0.2 ka). The past forest there had little open land
  (about 6%); every modern cell with that much summergreen has more open land. The evergreen
  share itself stays within today's range in the box (0.09 to 0.50 today; 0.40 at 6 ka, 0.22 at
  4.5 ka): what has no modern counterpart is the low open land (lowest today 7%, median 15%).
  Across the whole study area, 10-15% of past cells lie outside today's range at each time slice.
- *It is the conifer-to-deciduous swap.* Replacing evergreen by summergreen alone, with open land
  held fixed, reproduces almost the whole modelled 6 to 4.5 ka change in every month (May -0.094
  against -0.095).
- *The sign depends on the location term.* Refitting May on the same data without the location
  term turns the box's 6 to 4.5 ka change from -0.095 (darker) to +0.042 (brighter), but the fit to
  today's albedo falls from 97% to 67% of deviance explained. The data cannot pin down the
  evergreen effect here.

**Diagnostic figures (made 20 October; scripts in `tools/plotting/` on the migration branch).**
- `plot_training_support.R`: the cover triangle with today's mixes, their outer range and the past
  mixes outside it; the share outside at each time slice; and a map of how often each cell is
  outside. The log gives the share outside by more than 0.02, 0.05 and 0.10, since the outer range
  is a strict test.
- `plot_forcing_vs_training_support.R`: the vegetation forcing of each period with the cells
  outside the range outlined, showing which regional signals rest on extrapolation.
- `plot_northeast_cover_and_location.R` (added 28 October): for May in the box, today's
  evergreen share against latitude; today's albedo against evergreen share, coloured by
  latitude, with the evergreen effect at fixed latitude; and the model's albedo as evergreen
  replaces summergreen, with and without the location term. It shows the evidence for the first
  possible cause above, which the other figures do not.
- `plot_pollen_site_coverage.R`: the cells with a pollen-based cover estimate before
  interpolation. It bears also on question B2 of the earlier file (calibration on the interpolated
  field): the northeast is well sampled, the southern Plains very sparsely.

**What we propose to check.**
- The model's fitted albedo for pure evergreen and pure summergreen cover,
  month by month, against published values for conifer and deciduous
  forest.
- Whether the past cover mixes in the box fall outside the range of
  today's mixes used in the fitting.
- Whether the effect disappears with the land-only satellite albedo now
  being rebuilt.
- Spatially blocked cross-validation (already proposed on 16 October),
  which measures how well the model predicts places and mixes it has not
  seen.

**What we need from you.** Have you seen dark predicted albedo for
mixed conifer-deciduous cover before? Do you know whether your albedo
raster excluded water? And do you agree that the hemlock decline should
give a brighter surface, and so cooling, in this region?

## 2. Questions raised by the independent review of the hemlock result

*From Astra's interpretation of the northeast result, 20 October
(`2026-10-20_northeast_cover_effect_interpretation_codex_gpt6astra.md`). Its leading explanation:
in today's data, evergreen share follows latitude so closely that the model cannot tell the effect
of evergreen cover apart from the effect of being further north (colder, snowier); and the 4.5 ka
cover mixes have no close modern counterparts. Checks are under way.*

1. **What should the vegetation forcing represent?** The effect of past vegetation under today's
   climate and snow, or the total albedo change including past changes in snow? The model has no
   input for past snow.
2. **Which modern observations best show hemlock being replaced by deciduous forest in the
   northeast?** We would use them to test the direction of the model's effect.
3. **What do the pollen-based cover fractions measure:** share of land area, of vegetated area, or
   canopy cover? And how should shrubs map onto satellite land-cover classes?
4. **Which years does the "modern" (50 BP) vegetation slice represent,** and is it a fair match for
   satellite albedo from 2000-2009?
5. **Was taking the albedo at the cell centre deliberate?** Could the rebuilt land-only cell averages
   become the calibration albedo instead?
6. **Past cover mixes with no modern counterpart:** should their forcing be left out, given as a
   bounded range, or shown separately as unsupported?
7. **Would a snow-aware estimate built from albedo per cover class** (evergreen, deciduous, open;
   snowy and snow-free) be enough as a comparison for the paper, or should it replace the model if
   the model's cover effect stays unstable?

## 3. The rebuilt satellite albedo: choices made, and questions still open

*From the two independent reviews of the rebuilt MODIS albedo (20 October). Chris decided the
following on 20 October; they replace the wording in the earlier file (question on snow in the
satellite albedo), which said the land rule follows NASA's processing and that "no minimum" follows
published climatologies; both reviews found those statements wrong.*

**Decided (for your review).**
- A pixel counts as land if the product labels it land on more than half of the days it has a
  reading (2000-2009). Days without a retrieval are blank and are ignored. Keeping only land pixels is
  our choice: NASA also processes coastlines and shallow water.
- Days when the noon sun is more than 75 degrees from overhead are left out (as Jia et al. 2022 do);
  versions with 70 degrees (NASA's guidance that values beyond 70 are suspect) and with no cut-off are
  kept for comparison. Your raster shows no such cut-off: its winter values reach the north as far as a
  noon sun 80-85 degrees from overhead.
- Snow: the product's own daily snow flag. The build keeps snowy, snow-free and unknown-snow day
  totals; together with the unknown-snow part they mix back exactly to the all-days value.
- Averaging: within each year, the mean over all usable land pixel-days of the cell; then the years
  weighted equally. A mean, not a median, because forcing is linear in albedo (our judgement).

**Shoreline pixels: land only (Chris, 22 October, from the four test months; your view welcome).**
The product labels pixels touching a lake shore or coastline as a separate class. They are not
counted as land: the cell albedo is meant to describe the land surface the vegetation
reconstruction stands for, and these pixels mix in water. They matter in lake country and on coasts:
in the test months (March 2000, March 2005, July 2005, December 2005) the median cell has 15% of its
land-or-shoreline pixels on shorelines, and 44% of cell-months have more than 20%. Counting them would
make such cells darker by about 0.006 on average (5-95% range -0.04 to +0.03 where shoreline is over
half), mostly in summer (open water; July -0.005 overall) and hardly in December (-0.001). It would
add an albedo to only 52 of 7,078 cell-months. The build keeps the shoreline days per pixel, so this
can be changed later without rebuilding.

**Northern winter gap: the 75-degree rule stays, with a check without it (Chris, 29 October, from
the full build; your view welcome).** In winter the noon sun in the north is more than 75 degrees from
overhead, so the rebuilt albedo has no value there, and the calibration model leaves those cells out of
that month's fit. Your raster has the same gap, but a smaller one. Over the full 2000-2009 build, the
cells with an albedo in your calibration table but none in the rebuilt one are: November 581,
December 333, January 436, February 344 (March 6), of 2,860. The northernmost December value is at
53.5 N in the rebuild and 59.5 N in your raster. Without the sun-angle rule the gap shrinks to 106-167
cells a month (December to 57.5 N), but that keeps the low-sun values the product team calls least
reliable, over snow especially. Ten years barely helped (December: 1,327 cells from one year, 1,418
from ten), so the sun-angle rule sets the gap, not missing data. Where both have a value they agree:
median difference within 0.02, correlation 0.84-0.92 (November to February). The refit will also fit
November to February with the no-rule version, to show whether the forcing depends on this choice.

**Current defaults (Chris, 20 October). They can be changed later without rebuilding; tell us only if
you disagree.**
- *Today's snow share* (changed by Chris on 29 October, after reading the published precedents in
  full): NASA's monthly snow-cover product (MOD10CM), averaged per cell over 2000-2009, with the share
  of usable satellite retrievals flagged snowy compared beside it. The two published studies that mix
  snowy and snow-free MODIS albedo by a snow fraction, Barnes and Roy 2010 (JGR 115, G04033, eq. 3) and
  Ghimire et al. 2014 (GRL 41, 9087, eq. 1), both take the fraction from that product; the flag share
  depends on cloud, quality and sun-angle screening and has no precedent as a snow fraction.
  Chris (12 December, snow-mixing brief) approved weight 1 when MOD10CM lacks a fraction and
  flags night. Other missing MOD10CM fractions and missing retrieval shares drop the cell-month.
- *No minimum coverage:* every cell-month with any usable retrieval is used, and the counts (years,
  days, share of land observed) are kept beside each value. In July 2005, 30% of cells had
  full-quality retrievals for under 90% of their land (mostly Alaska and south of 30 N); there the
  full-quality and any-quality values differ by 0.014-0.020 on average.
  In late winter the full-quality requirement removes much more in the north: north of 60 N, the land
  pixels with at least one full-quality day in March 2005 were about half those with any usable day
  (5.9 against 12.1 million; July 2005: 10.3 against 12.7 million). Both versions are kept with their
  coverage, so the choice can be revisited once the whole decade is built (Chris, 22 October).
- *Days with unknown snow status* stay in the all-days value; their share and mean are reported, so
  the snowy, snow-free and unknown parts mix back exactly.

**Also decided (Chris, 20 October, for your review).**
- *Noon albedo.* The calibration albedo is the blue-sky albedo at local solar noon, which is what the
  MODIS albedo product provides (its direct-light albedo is defined for the noon sun; a
  sunlight-weighted daily albedo would need a different product). This is common practice: Bright et
  al. 2015 (Biogeosciences) use the MODIS direct-light albedo at local solar noon, Duveiller et al.
  2018 use the same noon-based product, and the Copernicus albedo product also defines its
  direct-light albedo at local noon. Your raster was very probably noon-based too, if it was made from
  the MODIS albedo product. Caveat for the methods: the radiative kernels respond to a monthly albedo
  that is in effect weighted by the day's sunlight; at low sun (snow, high latitudes) noon albedo is
  somewhat lower. Because the forcing uses differences between time slices, much of that offset
  should cancel (our reasoning, not yet checked).

## 4. Model 7 does not converge in January and May (follow-up to B4 in the earlier file)

In the headline 19 October run, model 7 stopped at the 500-step limit in January and May
(500 iterations in the saved fits), although it converged in those months in the 18 October run
(the table under B4), so neither month's 7-against-8
comparison there rests on a converged fit. A check refitting model 7 for those two months with
a 2000-step limit (started 22 October) was stopped unfinished on 26 October (Chris's decision):
it was not needed for any regression test, and with the machine shared by other jobs it had run
almost four days, against about two and a half hours for 500 steps on 19 October. The check
moves to the refit on the rebuilt MODIS albedo, where every model is fitted again; there, run
R's maths library (OpenBLAS) at one thread, because 48 threads per R process waiting on each
other was what made it slow.

## 5. The refit on the rebuilt albedo (from the plan and its review, 29 October)

*From Astra's plan for the refit and Fable's review of it (feature/single-config,
docs/cc/2026-10-29_refit_plan_*.md). Chris's decisions are in the decisions file there; in short, the
model is fitted again on the rebuilt land-only albedo for all-days, snow-free and snowy albedo, with
the any-quality and no-sun-angle-rule versions as sensitivities, and a control on your raster.*

1. **Is a snow-free winter albedo meaningful under a conifer canopy?** The product's snow flag
   describes the retrieval, not the ground: where a dense evergreen canopy hides snow on the forest
   floor, the day can be flagged snow-free, while open land is flagged snow-free only when it is
   bare. A calibration on snow-free days would then carry a bias that depends on cover type, in the
   very contrast the forcing rests on (evergreen against open land). Should the snow-free and snowy
   calibrations be limited to months or regions where this matters less, or is it a caveat to state?
2. **Should the snow-free and snowy calibrations use a minimum share or weights?** A cell whose
   snow-free days are 2% of its usable days enters the snow-free fit with the same weight as one at
   100%. The "no minimum coverage" default (section 3) was set for the all-days albedo. Fewer cells
   also enter the snow-free fits: on provisional counts, 1,764 of 2,808 cells have a snow-free value in
   March and 2,039 in April, the months of the largest northeast changes.
3. **If the northeast result stays unstable after the refit,** what further model or independent
   comparison would you accept for the paper (see also section 1 and item 7 of section 2)?
4. **For information (decided by Chris, 29 October):** script 5's share of observations inside the
   credible interval counted cells with no observation as misses (December read 0.56; on observed
   cells it is about 0.92). It will count only observed cells, for both albedo sources.

The cell mean over land pixels in place of the centre pixel is item 5 of section 2.

## 6. Which interval brackets the hemlock decline in your reconstruction?

*Raised 2 November 2026 by Chris's question whether forcing over 6 to 4.5 ka is right.*

**What we do.** The pipeline computes forcing between consecutive 500-year slices and adds the
steps within each reporting period (scripts 7a, 8 and 9), so the 4-6 ka bar is the change from 6 to
4 ka. For the northeast we also look at 6 to 4.5 ka on its own (the diagnostic figure of 28 October,
`tools/plotting/plot_northeast_cover_and_location.R`), chosen to bracket the decline at about 5.5 ka
and the low that follows; section 1 above used 6 to 4 ka.

**Why it matters.** The decline is abrupt and the slices are 500 years apart, so the interval we
choose decides how much of the change, and of any recovery, the northeast result includes. The
reporting period 4-6 ka also mixes the decline with other changes in those two thousand years.

**What we need from you.** In your reconstruction, which slices bracket the decline and the low
before any recovery: 6 to 4.5 ka, 6 to 5 ka, or another pair? (The binning of ages near slice
boundaries, question D2 of the earlier file, bears on this too.)

*Also for information (2 November):* Chris has asked for a cross-validation that chooses the albedo
model on its accuracy for cover mixes outside today's range, the northeast's case among them; the
design and protocol are on branch `cv-design` (`docs/cc/2026-11-02_cv_protocol.md`). The hemlock
result is reported after the choice and is not used to make it.

## 7. A local check of conifer against deciduous albedo in the northeast: dropped (5 November)

*Issue #27, closed. Records: `docs/cc/2026-11-05_northeast_forest_albedo_dropped.md`; the dropped code stays on branch `northeast-forest-check`.*

**What happened.** We planned a modern local check: nearby pure evergreen-needleleaf and deciduous-broadleaf 500 m
pixels in the northeast, compared month by month. Before reading any albedo, the pairs were counted: there were none.
MODIS labels only 0.6% of the box pure evergreen needleleaf (most conifer is "mixed forest"), and the few clean
conifer pixels are one patch in New Brunswick, far from any clean hardwood. Chris dropped the check (5 November) as
overcomplicating the method. Instead: the published comparisons (deciduous forest is generally brighter than
evergreen, by an amount that depends on season and snow: Jin et al. 2002; Hollinger et al. 2010; Zhao and Jackson
2014; Burakowski et al. 2016), and a month-by-month table of what the two candidate models do when evergreen cover is
swapped for summergreen, inside the cross-validation comparison.

**Questions that still matter.**
1. **Which modern forests stand in for hemlock?** Published contrasts are mostly spruce-fir and pine against
   hardwoods. Is that an acceptable guide to the sign for the hemlock decline, and where in the box was the decline
   strongest?
2. **Flux towers** (Harvard Forest's hemlock and hardwood towers, Howland, Bartlett): do you know of published tower
   albedos for hemlock against hardwood?
3. Already open (section 2, item 1): should the vegetation forcing represent cover effects under today's snow, or
   something else?
4. **Which MODIS retrievals did your albedo raster use** (full inversions only, or all qualities)? Also asked in the
   email of 5 November.

## 8. What the cross-validation's score can and cannot show (updated 10 November)

*From Astra's answer on the northeast and its design for the geographic gap, and Fable's reviews (branch
`cv-design`: `docs/cc/2026-11-03_cv_northeast_question_codex_gpt6astra.md`,
`2026-11-03_cv_geographic_sensitivity_design_codex_gpt6astra.md`; issue #24).
Updated from [CV protocol 2](2026-11-06_cv_protocol_v2.md) and Fable’s reviews
(`2026-11-06_cv_protocol_v2_review_fable.md`, `2026-11-06_cv_deep_band_review_fable.md`).*

Implementation check, 6 November: the code follows these decisions.

**Results, 6 to 7 November, and their review, 10 November**
(`2026-11-10_cv_protocol_v2_results_review_fable.md`, revised after Astra's check of the same day,
`2026-11-10_cv_protocol_v2_results_review_check_codex_gpt6astra.md`). Chris chose on 10 November to explore the
cover contrasts against published values, with no pass or fail, and to build the hindcast comparison tool.

- The rule chose location term 100 with straight-line cover (`loc100_linear`). Its pipeline run passed.
- Its lead over the flexible location term (500) comes mostly from four blocks in Alaska; elsewhere the two tie.
  Under this test the no-location and coarse-location versions and model 8's 200-basis cover term score clearly
  worse.
- The total forcing for 6 to 10 ka agrees across model 8, the coarse-location model and the chosen model because
  ice dominates it. The vegetation part differs between them in every period, and in sign from 4 to 12 ka
  (study-area mean, HadGEM3, W/m²: 4 to 6 ka -0.56, -0.25, +0.11; 6 to 8 ka -0.07, +0.27, +0.08; 8 to 10 ka
  -0.22, +0.30, -0.05; 10 to 12 ka +1.14, +0.91, -0.03).
- Set against published forest contrasts (Hollinger et al. 2010; Jin et al. 2002), the chosen model's
  evergreen-against-summergreen response agrees in June to October and has the opposite sign in November to
  January; model 8's northeast response has the opposite sign from March to October. On snow-free albedo the
  chosen model's sign matches the published one in eleven of twelve months. These last are exploratory fits, not
  yet reproduced, and they do not isolate snow as the cause: the snow-free table differs in its cells and in how
  well each is observed.
- From October to February the hindcast predicts north of the northernmost cell the calibration has an albedo
  for (north of 53.5 N in December, for half of the past cells).

The cross-validation chooses the calibration model by how well it predicts modern cells whose cover mixes lie outside
the range of the cells it was fitted on. Because unusual mixes are clustered in space, withholding them also leaves a
geographic gap: in the first run’s northeast holdout, 82 of the 83 cells were withheld, so every model had to predict
170-520 km from its nearest training cell. The hindcast, by contrast, predicts new cover at places the model was fitted
on. Today's data cannot observe changed cover at the same place directly (one albedo per cell and month).

**Decided by Chris, 6 November, after the first CV run:** version 2 tunes fifteen configurations using only
withheld observations less than 250 km from training; farther observations are reported beside the score. This
replaces the 3 November rule. It also compares the northeast response across location capacities and tests recovery
of known synthetic effects. Recovery failure prevents a northeast sign claim without changing predictive selection.

The nearby observations test the northeast’s less-open-land departure direction through the 0.05–0.10 cover-distance
band, but not at 0.10 or more. The nearby deep band carries 1.5% of the score’s weight on two blocks, all in another
direction; Chris accepts this with the limit reported. Synthetic recovery tests the historical-size exchange at the
northeast’s own cells under a stipulated truth, not the real response.

**Questions.**

1. Do you accept this basis for choosing the model, with its limits reported, or should the paper keep model 8 and
   show the chosen model as a sensitivity? In particular, is nearby modern skill below 0.10 plus synthetic recovery
   under a stipulated truth enough for the paper’s northeast claim? (Deep-band review, 6 November.)
2. Is a common cover response across regions acceptable for interpreting the northeast? The real-data capacity
   comparison and synthetic recovery test examine its stability and capability, but cannot establish the real
   regional response. (Protocol-2 review and separation tests, 6 November.)
3. Does the paper need a concurvity diagnostic at all? For the thin-plate cover forms it cannot be computed:
   the three cover fractions sum to one, so that basis is rank-deficient (744 of 748 on the April model-8 fit;
   established 6 November) and mgcv's worst-case value is meaningless (4.36 where the range is 0 to 1). Chris chose
   to leave those entries blank with the reason; predictions and standard errors are unaffected. Source:
   `2026-11-06_cv2_code_review_fable.md` and `2026-11-06_cv2_code_review_codex_gpt6astra.md`.
4. Would you accept calibrating snow-free and snowy albedo separately and mixing them by snow fraction (Barnes and
   Roy 2010; Ghimire et al. 2014), instead of one model of all-days albedo? And should the vegetation forcing hold
   modern snow fixed, or represent past changes in snow? That choice decides what such a mixture would estimate.
   On all-days albedo every version tested has the opposite sign to published evergreen-against-summergreen
   contrasts in some season. (Review of 10 November, sections 2.4 and 2.5; Astra's check, section 4.)
5. For the northeast hemlock decline, may observations of broadleaf-deciduous against needleleaf-evergreen forest
   stand for your reconstructed groups, which include shrubs and larch: for sign, for size, or for neither? Which
   sources would you use for the northeast? (Same review, recommendation 2; Astra's check.)
6. How should the paper present the vegetation forcing, which depends on the model version in every period: one
   model with the range across versions shown as model sensitivity, with the vegetation and ice parts separately?
   (Same review, section 2.3; Astra's check, section 2.)
7. Is one continental cover response acceptable for interpreting the northeast, given that its summer estimate
   changes when only the albedo of cells elsewhere changes? (Astra's check, section 4. This sharpens question 2.)
8. In October to February the pipeline predicts albedo for past cells north of every cell the calibration has a
   winter albedo for. Should those cell-months be shown, masked, or weighted out, given how little winter sun they
   receive? (Astra's check, section 7; the count is in the review, section 2.1.)

**Andria's answer, and Chris's direction of 15 November.** In the shared Word document (her answers were
there by the call of 12 November) Andria agrees that the calibration model should be chosen by testing on
data the model has not seen, not by AIC. She thinks spatially blocked cross-validation makes sense and likes
the idea of also using land-cover composition to choose the holdout folds. She wants the models compared with
and without the location term, above all for cover mixes that are poorly represented today, and the northeast
reversal understood before the final model is settled. From Chris's notes of the call: whether the location
term is needed at all, what it is telling us (Andria thinks of it as a proxy for climate) and how it is built
are to be explained.

Protocol 2 does not yet do what she agreed to. Its folds are chosen by how unusual a cell's cover is; the
scored cells lie within 250 km of a training cell (half of them within about 130 km); spatial structure
enters only through the standard errors, which resample 5 x 5 degree blocks, and through one spatially
blocked holdout that is reported for two models and not used to choose. Chris, 15 November: "I think we need
to deal with spatial autocorrelation somehow and ideally would do it as a single CV method that handles that
alongside the generalisation to unseen land cover." Parked on his instruction, to return to: nothing is
designed or run. Until then protocol 2's choice of model is provisional.

## 9. Other regions and periods as test cases (10 November)

*From Chris's direction of 10 November and the case-study search of the same day
(`2026-11-10_case_study_candidates.md`, a search agent's report, not yet reviewed).*

Chris, 10 November: "I don't want to get too hung up on the north east and the hemlock decline. It is one
interesting feature to look at because we know something happened then with the vegetation and we know the effect
it should have had on Albedo. So it makes a good test case for the modelling. But there might be other times and
regions where we can also say something interesting based on what we know happened in the past there with the
vegetation or the climate - so we should explore those options too."

The search ranked eleven candidates. Its first three beside the hemlock decline: the land clearance at European
settlement in the eastern United States (500 to 50 BP); the rise of spruce in Quebec and Labrador (6 to 2.5 ka),
with north-west Canada (10 to 8 ka) as a second region; and the prairie's advance and retreat at the
prairie-forest border in the Midwest (10.5 to 8 ka; 4.5 to 0.5 ka).

**Questions.**

1. Which of these would you accept as test cases, and are there others you would add from what you know of the
   reconstruction? (Search report, sections 1 and 2.)
2. What does the 50 BP slice (samples of 1850 to 2024) stand for in the eastern United States: the peak of
   clearing, or today's regrown forest? The land-clearance case depends on it. (Search report, questions.)
3. Why does the rise of pine in the south-east hardly show as evergreen cover in the reconstruction? (Same.)
4. How much does leaving poplar and aspen out lower early-Holocene summergreen cover in Alaska and north-west
   Canada? (Same.)
5. Is the single-slice jump of evergreen cover in the South-west at 9.5 ka real (0.29, 0.57 and 0.32 at 10, 9.5
   and 9 ka)? In two of the three pipeline runs the South-west and the Southern Plains supply much of the
   continental vegetation forcing between 6 and 0.5 ka, on very few pollen cells. (Search report, section 6.)

**Call of 12 November.** Chris's note from the call asks the same thing ("Are there other events like hemlock
decline?"). No answer from Andria is recorded yet; the search of 10 November is the starting list.

**Checked, and decided, 16 November.** Astra checked the candidates against the land cover the pipeline uses
(`2026-11-16_case_studies_check_codex_gpt6astra.md`): the four leading changes are clearly visible, with 95%
interpolation intervals from the posterior draws (points of cover, younger minus older): land clearance, 500 to 50
BP, open land +11.8 [5.6, 17.4] over 215 cells; Quebec-Labrador, 6 to 2.5 ka, evergreen +18.0 [11.0, 25.4] and
summergreen -17.5; hemlock decline, 6 to 4.5 ka, evergreen -18.0 and summergreen +18.7; prairie advance, 10.5 to 8 ka,
open land +19.6 [12.6, 26.2], and its retreat, 4.5 to 0.5 ka, -9.7. The land clearance ends at the calibration slice,
and the eastern United States partly reforested afterwards, so it can only show whether the model responds
plausibly to opening; 500 to 200 BP on the Atlantic seaboard (open land +13.7 points, 58 cells) avoids the fitted
end. Chris chose the hemlock decline, Quebec-Labrador and the prairie advance and return as the main diagnostic
cases, with the land clearance as a secondary check; and to judge each case's expected albedo change as the
vegetation's effect under today's snow, as the pipeline models it, "until/if we start including past snow changes
in the model".

6. Where summergreen cover includes shrubs (Quebec-Labrador especially), would you accept forest albedo analogues
   only as a qualitative check, or do you know of shrub or woodland albedo evidence that would allow a quantitative
   comparison? (Astra's check, question 4.)

## 10. Glacier albedo: what the literature supports (16 November)

*From your answer of 12 November and Astra's search (`2026-11-16_glacier_albedo_codex_gpt6astra.md`).*

You asked for literature-supported values with a seasonal cycle, and sensitivity analyses; you also said the two
seasonal columns in `albedo_glacier_monthly.csv` were essentially made up. Astra found no published twelve-month
albedo series for the deglacial North American ice sheets. The fixed 0.68 has numerical precedent: the North
American ice-sheet mean in the FAMOUS-ice simulations (Gandy et al. 2023, JGR Earth Surface, Table 2; ensemble 0.56
to 0.75) and Greenland's summer ablation-area albedo from MODIS (Alexander et al. 2014, The Cryosphere, Table 3).
Bradley et al. 2024 give 0.50 to 0.55 over exposed ice in summer and above 0.80 over dry snow (21 ka).

**Decided, 16 November (Chris):** keep 0.68 for now, with 0.50 and 0.80 as sensitivity cases shown prominently, and
keep trying to source seasonal cycles and more justifiable values: "we know there is variation during the year and
with latitude so we shouldn't ignore it." Astra is looking, read-only, for monthly ice albedo by latitude from
transient deglacial simulations (for example Kapsch et al. 2021). The glacier albedo does not enter the vegetation
part of the forcing, under either split rule: it changes only the ice part and the total.

1. Do you know a modelling group whose deglacial simulations (about 12 to 8 ka) could supply monthly ice-sheet
   albedo, ideally by latitude?

## 11. From the review of the methods draft (3 December 2026)

*Questions 1-2: noted for you since 24 November (`2026-11-27_handover_to_laptop.md:92-94`); question 3: the methods-wording reviews of 2 December (`2026-12-02_methods_wording_*`).*

1. Which claim should the choice of model support: prediction at new places, the right change of albedo when cover
   changes at a known place, or both, with the limits of each stated?
2. Should the paper say the location term stands for climate, chiefly snow? You described it as a proxy for climate
   (section 8); the fitted term itself cannot show what it measures.
3. CACK has no kernel value in polar night, so its mean there covers fewer months than HadGEM3's and CAM5's (which
   store zero). Keep the mean over the months with a value and say so, or count those months as zero (a code change)?
4. Forcing uncertainty (Chris asked to raise this at the next meeting, 3 December). The forcing uses each cell's mean
   over 100 simulated albedo draws; those draws carry only the albedo model's residual noise, and their spread is not
   carried to the forcing. You asked (12 November) to carry both the land-cover draws and the albedo model's own
   uncertainty. Should the forcing be reported as a mean with a spread, and from which sources of uncertainty?
5. *From the varying-coefficient design, 4 December (`2026-12-04_varying_coefficient_candidate_*`).* A sixteenth candidate
   lets the evergreen and summergreen effects change with latitude; it was added after protocol 2's results were seen. If it
   is chosen, the hindcast applies its slope at past cells north or south of the cells it was fitted to in that month (more so
   in winter), and no score checks that. Should such cell-months be shown as they are, masked, or flagged?

## 12. From the buffered cross-validation (13 December 2026)

*Chris asked on 13 December to put these to you; records `2026-12-13_cv_model_choice_*` (Astra 6.3's advice, Fable's
review, their reconciliation). Nothing is final: the model stays loc100_linear for now, and a full run with loc12_linear
is under way to show which forcing results depend on the choice.*

1. Which score should choose the main albedo model? Scored on held-out cells near training cells, the wide location term
   (loc100_linear) is chosen; scored on held-out cells at least 590 km from any training cell (and again at 838 km), a
   narrow one (loc12_linear) is chosen, with loc30_linear scoring best. The hindcast predicts at places the model was
   fitted to (about 94% of the past cover outside today's range lies at fitted places), which favours the nearby score;
   you favoured spatially separated testing. Neither score tests the cover slopes the forcing uses.
2. Should the paper show the forcing under both models (for example the second in the supplement), or only the chosen one?

## 13. From the fixed snow levels (16 December 2026)

*Records `2026-12-13_fixed_snow_levels_*`, `2026-12-14_fixed_snow_levels_reconciliation_codex_gpt63astra.md`,
`2026-12-16_all_snowy_code_review_*`.*

1. The fully snowy level puts snow where the snowy model had no snowy data nearby, for example across the south in
   June and September. Should it be quoted for the whole domain, or only for the months and places where snow occurs
   today? (The halfway levels first planned between today's snow and fully snowy were replaced on 21 December by
   today's snow times 0.75 and times 1.25. Chris chose the 25% as a sensitivity range; it is not a reconstruction of
   past snow. Those two levels add snow only where MODIS sees some today, so the question no longer applies to them.)

## 14. From the methods and results skeletons in the shared manuscript (17 December 2026)

*Skeletons reviewed by Astra 6.3 and Fable with one reconciliation each, and typed
into the shared manuscript document (paleo_RF_manuscript_v1) under Methods, Results and Supporting Information. These
questions were first listed at the end of the Methods and Results there; they were moved here on 17 December so the
manuscript holds only text for the paper. Each gives the options and what the current runs do meanwhile. Where one
repeats a question above, the answer to either settles both.*

### Methods
1. Class names. Which names and abbreviations does the paper use for the three classes, and what are the fractions of (land area, vegetated area, canopy)? Options: the published ETS/STS/OVL or ET/ST/OL. Meanwhile: ET, ST, OL.
2. Which result leads? Options: vegetation forcing with the total beside it, or the total with vegetation as a part. Meanwhile: the main figure shows the total; the vegetation part is summarised for one kernel only.
3. Model and validation design. Which design guides the main estimate, and is the paper claiming prediction at new places or correct change at a known place? Options: nearby (location term with 100 basis functions), buffered (12), or both models shown together. Meanwhile: 100.
4. Snow. Which treatment gives the main estimate, are the five snow levels (snow-free, today's snow times 0.75, today's, times 1.25, fully snowy) in the main text or the supplement, and is the fully snowy level quoted for the whole study area or only where snow occurs today? Options: the all-days model, the snowy and snow-free mix at modern snow, or both. Meanwhile: all-days.
5. Ice conventions. Options: older raster or NADI-1 best estimate; 1 ka ice at the three youngest slices or another rule; keep the readvance averaging or use the reconstructed fractions; older-exposed or smaller-exposed attribution; confirm area-share ice. Meanwhile: older raster, 1 ka ice, averaging, older-exposed, area-share.
6. Ice outlines. The maps use a set of 21 ice outlines (1 to 21 ka) whose source is not recorded. Do you know where they come from, and what do the cover values mean in cells the land-cover product flags as ice? Meanwhile: used as given; if the source cannot be found, the paper will say so.
7. Glacier albedo. Options: 0.68 with 0.50 and 0.80 as sensitivities, or a documented seasonal series; drop the unsupported monthly values. Meanwhile: 0.68, awaiting advice from Andria's Earth-system-modelling colleague.
8. Time comparison. Options: changes over the seven unequal periods, rates, or change from a common reference slice (50, 200 or 500 BP); and should the monthly breakdown be made for the vegetation part? Meanwhile: changes over periods; breakdown of the total.
9. Regions. Which windows (existing or revised), and are they results, tests of the model, or both? If tests, the expected sign and its source belong in Methods. Meanwhile: working windows from a search, treated as diagnostic cases.
10. Model interpretation. Describe the location term as unexplained variation or discuss a climate reading; are separate monthly fits acceptable; is one continental cover response adequate for regions; and how to report forcing from past cover with no modern counterpart and from northern winter cells (show, restrict, or bound)? Meanwhile: shown, not marked.
11. Satellite processing. Should the paper keep excluding shoreline pixels, keep equal weight for cells with few retrievals, and keep noon albedo with sunlight-weighted kernels? How should it acknowledge snow hidden under conifers? Meanwhile: all kept.
12. Forcing conventions. Can you confirm the study-area limits (inherited, not chosen), equal month weights and whole-cell areas? For CACK, should polar-night months be left out or counted as zero? Meanwhile: all kept, with polar-night months left out.
13. Kernels. Can you confirm the three all-sky kernels and which one leads, and should clear-sky kernels be reported too? Meanwhile: HadGEM3 leads; clear-sky kernels (HadGEM3 and CAM5) were compared once, with the original model.
14. Uncertainty. Build the interval Andria asked for on 12 November (land-cover and model uncertainty), or report sensitivity comparisons only and state the missing interval; and compute forcing from the fitted mean or from the mean of 100 simulated values? Meanwhile: mean of 100 values, no interval. (Chris, 17 December: ask Andria first; nothing built.)
15. Supplementary comparisons. In the paper, the supplement, or out: the AIC model sequence and spatial experiments (recommended: out), all-or-nothing ice, month-by-month glacier albedo, other albedo builds, the sixteenth candidate, published cover contrasts. Meanwhile: all computed.
16. Maps and summaries. Which calculation draws the maps (the forcing table, or the separate map calculation with different ice rules), which makes the regional numbers, and is a land-cover series shown (and with which weights)? Meanwhile: separate map calculation; no cover series.
17. Choices made on 14 October. Have you reviewed the choices Chris made then: the global-equivalent comparison, summing pairs within periods, the 48 masked ice-cap cells, land-mean elevation and the all-sky kernels? Meanwhile: applied.
18. Modern pairing and upstream citation. The paper assumes that the youngest slice (1850–2024 CE) represents the spatial contrasts in cover during 2000–2009, when the albedo was observed. Is that enough, or are sample ages needed? Should the age–depth step be cited as Dawson et al. 2025, or should Tunski et al. (in prep) be added? Meanwhile: assumption stated; Dawson et al. 2025.
19. Run and release. Which run supplies the paper's numbers, and what archive and code release? Meanwhile: two full runs (older raster, NADI-1) exist; no release.
20. Journal. Which journal do you have in mind? It sets the main-text length and whether the input maps stay in the main text. Meanwhile: eight subsections.

### Results
21. Which models count when the paper says a result "holds across models"? Options: the two selected by cross-validation, with a sentence on the original model's reversal; those two plus the original model as a table row (runs exist); also the model with 30 basis functions (a new run). Meanwhile: the two, with the sentence. (Which model leads is question 3.)
22. Which slice is "the present" for statements since the mid-Holocene? Options: the youngest slice (includes the land clearance), 500 BP (before it), or both. Meanwhile: period changes only; both endpoints wherever a sum is shown. (Time comparison in general is question 8.)
23. Is the sensitivity table in the main text or the supplement? Options: main text, or supplement with one figure panel. Meanwhile: drafted for the main text; the journal decides (question 20).
24. Should the early-Holocene total also be given as one sum from 11.5 to 6 ka? Options: replace the period totals, add it beside them, or leave it out. Meanwhile: period totals only.
25. About 70% of the 4–6 ka vegetation forcing in the more flexible model comes from November to March. Should the paper explain this, and how? In November to January this model makes evergreen cover brighter than summergreen, against published contrasts, and 22–38% of the area lies north of the calibration data; March has the usual sign. Meanwhile: the share is stated without explanation.
26. Should the Results state an upper bound on the vegetation forcing since 6 ka as a global equivalent ("a few hundredths of a W m⁻²")? Options: state it, or give the values only. Meanwhile: values only.
27. If a forcing interval is wanted (question 14): after coefficient uncertainty, is land-cover uncertainty added as a separate variance or by a joint calculation? Meanwhile: no interval.
28. Albedo-change maps in the supplement: in albedo units by season, or weighted by the kernel? Meanwhile: albedo units by season.
29. Should the NADI-1 minimum and maximum also be shown for the vegetation part, or for totals only? Meanwhile: totals only.
30. Should the simpler model also be run with the snowy and snow-free mix (two new fits)? Meanwhile: no; one change at a time.
31. Is a comparison with the vegetation prescribed in climate-model experiments part of this paper? Options: a Discussion sentence citing Dawson et al. 2025, or a matched analysis needing the prescribed fields. Meanwhile: a Discussion sentence.
