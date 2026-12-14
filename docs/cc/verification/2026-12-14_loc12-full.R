# Full run with loc12_linear, the model the buffered cross-validation chooses (590 km; Chris approved
# the run on 13 December 2026, after Astra 6.3's advice, Fable's review and their reconciliation:
# docs/cc/2026-12-13_cv_model_choice_*). Same settings as the all-days baseline full-run-dalton
# (50649fb: Dalton ice by default, glacier albedo 0.68, no snow mixing, seed 1549466984), except the
# calibration model, so the two runs differ in that alone. Script 4 is run: its prediction fits are
# loc12_linear's. Afterwards the existing comparison tool sets the two hindcasts side by side.
verify   = '/home/expert/Documents/contracting/Andria/paleo-RF-verify'
baseline = file.path(verify, '50649fb/.rundirs/full-run-dalton')                       # loc100_linear
cv       = file.path(verify, '1d31cfc/.rundirs/cv2-holdouts/output/cross_validation_v2')  # protocol 2 outputs
list(
  name     = 'loc12-full',
  commit   = '8c6a9934ec4b82f6a73ce30ae254b51304de9223',
  config   = 'config.R',
  settings = list(analysis = list(calibration = list(model_id = 'loc12_linear'),
                                  draws = list(seed = 1549466984))),
  scripts  = c('scripts/1_veg_lct_prep.R', 'scripts/2_calibration_lct_bluesky.R',
               'scripts/3_plot_cal_lct_albedo.R', 'scripts/4_calibration_model.R',
               'scripts/5_calibration_eval.R', 'scripts/6_prediction_model.R',
               'scripts/7_plot_preds.R', 'scripts/7a_alb_diff_full.R',
               'scripts/8_radiative.R', 'scripts/9_forcing_barplot.R',
               'scripts/10_forcing_breakdown.R'),
  checks   = list('tests/test_config.R', 'tests/test_paths.R', 'tests/test_forcing_breakdown.R',
                  c('tools/compare_cv_hindcasts.R', '.rundirs/loc12-full/comparison', cv, baseline,
                    '.rundirs/loc12-full', '--fill-missing')),
  rscript  = 'tools/rscript.sh',
  env      = c(THREADS = '8', OPENBLAS_NUM_THREADS = '1'))
