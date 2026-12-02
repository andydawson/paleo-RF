# Full run of chris-dev (50649fb) with the chosen model loc100_linear and the NADI-1 best estimate (analysis$ice$fraction_source = 'nadi1_optimal'):
# the first run with every merged method (Chris, 2 December 2026; agreed with Andria on 27 November,
# for the hemlock-decline sanity check). Glacier albedo 0.68; the snowy/snow-free weighting is not built.
# Script 4 is not rerun: its 193 outputs (the ladder and the loc100_linear prediction fits) are copied
# from the 7 November winner run (1d31cfc), whose calibration fits are the same model on the same table.
# Since 1d31cfc script 4 has lost only dead code; the check below requires this run's calibration table
# to be byte-identical to that run's, or the copied fits would not belong to it. Seed as on 7 November.
winner = '/home/expert/Documents/contracting/Andria/paleo-RF-verify/1d31cfc/.rundirs/cv2-winner'
record = readLines(file.path(winner, 'runs/4_calibration_model/20261107T000004.820Z_2786137.md'))
section = record[(which(record == '## Outputs') + 1):(which(record == '## Figures') - 1)]
outputs = regmatches(section, regexpr('output/calibration/[^`]+', section))
stopifnot(length(outputs) == 193)
same_table = "stopifnot(unname(tools::md5sum('.rundirs/full-run-nadi1/data/calibration_modern_lct_interp_bluesky.RDS')) == '67f258c3a2d97f729bb7139ae4940fc5')"
list(
  name     = 'full-run-nadi1',
  commit   = '50649fb6fff774b00d6552b72755f36830c4bb9f',
  config   = 'config.R',
  settings = list(analysis = list(draws = list(seed = 1549466984), ice = list(fraction_source = 'nadi1_optimal'))),
  copy     = lapply(outputs, function(p) c(file.path(winner, p), p)),
  scripts  = c('scripts/1_veg_lct_prep.R', 'scripts/2_calibration_lct_bluesky.R',
               'scripts/3_plot_cal_lct_albedo.R', 'scripts/5_calibration_eval.R',
               'scripts/6_prediction_model.R', 'scripts/7_plot_preds.R', 'scripts/7a_alb_diff_full.R',
               'scripts/8_radiative.R', 'scripts/9_forcing_barplot.R', 'scripts/10_forcing_breakdown.R'),
  checks   = list(c('-e', same_table), 'tests/test_config.R', 'tests/test_paths.R', 'tests/test_forcing_breakdown.R'),
  rscript  = 'tools/rscript.sh',
  env      = c(THREADS = '8', OPENBLAS_NUM_THREADS = '1'))
