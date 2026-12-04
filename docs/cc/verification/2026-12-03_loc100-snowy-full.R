# Full run from the loc100_linear snowy refits (Chris, 3 December 2026: "Run both now"), so all-days, snowy
# and snow-free can be compared on the hemlock decline. As full-run-dalton (old ice, glacier albedo 0.68),
# with script 4's fits copied from the three month-split refit parts (all PASS, reports committed at 2ee37d1),
# as runs 2 and 7 of November did. Same fixed seed 1549466984. No anchors: new results by design.
verify = '/home/expert/Documents/contracting/Andria/paleo-RF-verify'
parts  = c('37fe2a7/.rundirs/loc100-snowy-fit-jan-apr',
           '7c888c1/.rundirs/loc100-snowy-fit-may-jun-sep',
           '24e64f0/.rundirs/loc100-snowy-fit-oct-dec')
fits = unlist(lapply(parts, function(p) {
  f = list.files(file.path(verify, p, 'output/calibration'), pattern = '\\.RDS$', full.names = TRUE)
  if (!length(f)) stop('no fits in ', p)
  f
}))
list(
  name     = 'loc100-snowy-full',
  commit   = '85057e275fc48580208ea9dcca92272ba0083bbe',
  config   = 'config.R',
  settings = list(analysis = list(months = c('jan', 'feb', 'mar', 'apr', 'may', 'jun', 'sep', 'oct', 'nov', 'dec'), albedo = list(statistic = 'snowy'), draws = list(seed = 1549466984))),
  copy     = lapply(fits, function(f) c(f, file.path('output/calibration', basename(f)))),
  scripts  = c('scripts/1_veg_lct_prep.R', 'scripts/2_calibration_lct_bluesky.R', 'scripts/3_plot_cal_lct_albedo.R',
               'scripts/5_calibration_eval.R', 'scripts/6_prediction_model.R', 'scripts/7_plot_preds.R',
               'scripts/7a_alb_diff_full.R', 'scripts/8_radiative.R', 'scripts/9_forcing_barplot.R',
               'scripts/10_forcing_breakdown.R'),
  checks   = list('tests/test_config.R', 'tests/test_paths.R', 'tests/test_forcing_breakdown.R'),
  rscript  = 'tools/rscript.sh',
  env      = c(THREADS = '8', OPENBLAS_NUM_THREADS = '1'))
