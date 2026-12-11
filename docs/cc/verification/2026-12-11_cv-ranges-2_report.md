# Verification cv-ranges-2: PASS

- verdict: **PASS**
- commit: bc15a9df1645802b3ae4fe55eb38ec7202764ce0
- spec: `docs/cc/verification/2026-12-11_cv-ranges-2.R`
- started 2026-12-11 19:51:21 UTC, finished 2026-12-11 19:52:39 UTC
- worktree `/home/expert/Documents/contracting/Andria/paleo-RF-verify/bc15a9d` at bc15a9df1645802b3ae4fe55eb38ec7202764ce0; 0 frozen inputs linked from the main checkout
- run folder `.rundirs/cv-ranges-2`; configuration `.rundirs/cv-ranges-2/config_used.R` (from `config.R`); 0 files copied in
- runner `tools/rscript.sh` with THREADS=1 OPENBLAS_NUM_THREADS=1

## Scripts


## Anchors


## Checks

- `tests/test_cross_validation.R`: exit status 0
- `tests/test_cross_validation_stages.R`: exit status 0
- `tools/check_cv_far_cells.R /home/expert/Documents/contracting/Andria/paleo-RF-verify/1d31cfc/.rundirs/cv2-holdouts .rundirs/cv-ranges/out`: exit status 0
- `-e 
baseline = '/home/expert/Documents/contracting/Andria/paleo-RF-verify/a3df6c3/.rundirs/cv-autocorr-check-4/out'
out = '.rundirs/cv-ranges/out'
read_table = function(dir, name) read.csv(file.path(dir, paste0(name, '.csv')))
# The run predates loc100_varying, whose rows are empty here; every original row must be unchanged.
for (name in c('distance_scores', 'distance_feasibility', 'far_by_direction', 'far_by_block', 'far_at_place')) {
  new = read_table(out, name)
  if (!is.null(new$model)) new = new[new$model != 'loc100_varying', ]
  rownames(new) = NULL
  if (!identical(new, read_table(baseline, name))) stop(name, ' differs from the 4 December baseline')
}
original = read_table(baseline, 'semivariogram')
raw = subset(read_table(out, 'semivariogram'), errors == 'raw', select = names(original))
rownames(raw) = NULL
stopifnot(nrow(raw) == 1512L, identical(raw, original))

# Each original model, month and holdout must still be represented exactly once.
series = function(rows) with(rows, paste(model, month, holdout))
expected = unique(series(original))
ranges = read_table(out, 'semivariogram_ranges')
stopifnot(nrow(ranges) == 72L, sum(ranges$correlation_at_buffer[ranges$model == 'lin_cover_noloc'] == 0, na.rm = TRUE) == 17L, !anyDuplicated(series(ranges)), setequal(series(ranges), expected))
cat('cv-ranges: unchanged scores and one range row per series\n')
`: exit status 0

## Failures

- none
