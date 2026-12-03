# plot_cv_sampling.R: one page explaining how protocol 2's cross-validation samples its cells,
# drawn from a finished protocol 2 run (docs/cc/2026-11-06_cv_protocol_v2.md).
#
# WHY (Chris, 3 December 2026, for Andria): so she can see which withheld cells chose the model and
# judge the choice. Three panels, one holdout (April, the holdout towards less open land and more
# summergreen) as the example: (a) where the withheld cells are, (b) where they sit in the cover
# triangle, (c) how the one-standard-error rule chose among the fifteen candidates.
# A diagnostic, not a pipeline step; run from the repository root:
#   Rscript tools/plotting/plot_cv_sampling.R
# Writes figures/diagnostics/cv_sampling.pdf and .png.

# The finished runs it reads (read only): protocol 2's holdouts and scores, and the far-cell check.
RUN_DIR    = '/home/expert/Documents/contracting/Andria/paleo-RF-verify/1d31cfc/.rundirs/cv2-holdouts'
FAR_SCORES = '/home/expert/Documents/contracting/Andria/paleo-RF-verify/b140008/.rundirs/cv-far-cells-4/far/far_scores.csv'
HOLDOUT = 'd2'    # the example holdout and month
MONTH   = 'apr'

source('tools/cross_validate_albedo.R')   # protocol 2's helpers; its command-line block does not run
source('R/map_helpers.R')
run   = run_begin('plot_cv_sampling')
paths = run$paths
library(ggplot2)
library(patchwork)

holdouts = readRDS(cv_file(RUN_DIR, 'holdouts.rds'))
cal      = readRDS(file.path(RUN_DIR, 'data', 'calibration_modern_lct_interp_bluesky.RDS'))
scores   = utils::read.csv(cv_file(RUN_DIR, 'scores.csv'))
far      = utils::read.csv(FAR_SCORES)

# Training rows exactly as the fits took them (tools/cross_validate_albedo.R, stage_fit).
rows     = complete_rows(cal, MONTH)
training = cal[rows & !membership_for(holdouts, cal, HOLDOUT), ]
withheld = holdouts$validation[holdouts$validation$holdout == HOLDOUT & holdouts$validation$month == MONTH, ]
withheld = cbind(withheld[c('x', 'y', 'km')], cal[withheld$calibration_row, c('OL', 'ET', 'ST')])
withheld$role = ifelse(withheld$km < CV_NEARBY_KM, 'nearby', 'distant')
n = c(all = sum(rows), training = nrow(training), withheld = nrow(withheld),
      nearby = sum(withheld$role == 'nearby'), distant = sum(withheld$role == 'distant'))
print(n)
fmt = function(v) format(v, big.mark = ',')

colours = c(training = 'grey70', nearby = '#e66101', distant = '#5e3c99')
role_labels = c(training = sprintf('training (%s)', fmt(n['training'])),
                nearby = sprintf('withheld, under %d km from training (%s): these choose the model', CV_NEARBY_KM, fmt(n['nearby'])),
                distant = sprintf('withheld, %d km or more (%s): separate check only', CV_NEARBY_KM, fmt(n['distant'])))
cells = rbind(data.frame(training[c('x', 'y', 'OL', 'ET', 'ST')], role = 'training'), withheld[c('x', 'y', 'OL', 'ET', 'ST', 'role')])
cells$role = factor(cells$role, names(colours))

# --- a. the map -----------------------------------------------------------------------------
window = run$cfg$presentation$map_windows$diagnostics
land = prepare_boundaries(read_input(run, path_file(paths, 'boundaries_ll')), window)
panel_map = ggplot() + geom_tile(aes(x, y, fill = role), cells) +
  scale_fill_manual(values = colours, labels = role_labels, name = NULL) + guides(fill = guide_legend(ncol = 1)) +
  boundary_layers(land, window, colour = 'grey30', linewidth = 0.15) +
  theme_bw(base_size = 12) + theme(legend.position = 'bottom', legend.text = element_text(size = 12)) +
  labs(x = NULL, y = NULL, title = 'a. Where (April): cells withheld towards\nless open land, more summergreen',
       subtitle = sprintf('%s of %s cells withheld; %s stay in training', fmt(n['withheld']), fmt(n['all']), fmt(n['training'])),
       caption = paste('Withheld by cover, not by place. No buffer: every other cell stays in training,',
                       'including neighbours of orange cells.\n250 km is a judgement. One of three holdouts, one of twelve months.'))

# --- b. the cover triangle -------------------------------------------------------------------
frame = data.frame(px = c(0, 1, 0.5, 0), py = c(0, 0, sqrt(3) / 2, 0))
angle = holdouts$directions$angle[holdouts$directions$direction == HOLDOUT] * pi / 180
start = colMeans(cover_triangle_xy(training))
arrow_xy = data.frame(x = start[1], y = start[2], xend = start[1] + 0.3 * cos(angle), yend = start[2] + 0.3 * sin(angle))
cells_xy = cbind(cover_triangle_xy(cells), role = cells$role)
role_scale = scale_colour_manual(values = colours, guide = 'none')
panel_triangle = ggplot() +
  geom_path(aes(px, py), frame, colour = 'grey40') +
  geom_point(aes(px, py, colour = role), cells_xy[order(cells_xy$role), ], size = 0.7) + role_scale +
  geom_path(aes(px, py), training_hull(cal[rows, ]), colour = 'grey50', linetype = 'dashed', linewidth = 0.4) +
  geom_path(aes(px, py), training_hull(training), colour = 'black', linewidth = 0.9) +
  geom_segment(aes(x, y, xend = xend, yend = yend), arrow_xy, linewidth = 1.1, arrow = arrow(length = unit(0.25, 'cm'))) +
  annotate('text', x = c(0.04, 0.96, 0.5), y = c(-0.06, -0.06, 0.91), size = 4.2,
           label = c('open land', 'summergreen', 'evergreen')) +
  coord_equal(clip = 'off') + theme_void(base_size = 12) +
  labs(title = 'b. Why: the withheld cells are cover mixes\noutside the remaining training range',
       subtitle = paste('bold line: range of the training cells left;\ndashed: range of all modern cells;',
                        sprintf('arrow: the direction withheld (%.0f degrees)', angle * 180 / pi)))

# The far-check numbers quoted in panel c's caption: the far-cell leader, and how far behind it the
# models simpler than the chosen one that keep a location term are; printed so they can be checked.
simpler = far[far$eligible & far$coefficients < scores$coefficients[scores$chosen] & CV_LOCATION_K[far$model] > 0, ]
far_se_behind = simpler$far_difference / simpler$far_se_difference
cat('far check: leader', far$model[which(far$far_difference == 0)], '| chosen', scores$model[scores$chosen],
    '| simpler, SE behind:', sprintf('%s %.2f', simpler$model, far_se_behind), '\n')

# --- c. the choice -------------------------------------------------------------------------
cover_words = c(linear = 'linear cover', tp50 = 'smooth cover (50)', tp200 = 'smooth cover (200)')
scores$name = sprintf('%s, %s  [%d coef.; RMSE %s]',
                      ifelse(CV_LOCATION_K[scores$model] == 0, 'no location',
                             sprintf('location (%d)', CV_LOCATION_K[scores$model])),
                      cover_words[CV_COVER_FORM[scores$model]], scores$coefficients,
                      ifelse(scores$eligible, sprintf('%.3f', scores$rmse), '-'))
scores$name = factor(scores$name, scores$name[order(-scores$coefficients)])
scores$se_behind = ifelse(scores$difference == 0, 0, scores$difference / scores$se_difference)
scores$label = ifelse(scores$eligible, sprintf('%.2f', scores$se_behind), 'not eligible: one fit failed')
scores$at = ifelse(scores$eligible, scores$se_behind, 1.2)
panel_choice = ggplot(scores, aes(at, name)) +
  geom_vline(xintercept = 1, colour = '#e66101', linewidth = 0.8) +
  geom_point(aes(colour = chosen), data = scores[scores$eligible, ], size = 3) +
  geom_text(aes(label = label), hjust = -0.25, size = 3.8) +
  scale_colour_manual(values = c(`TRUE` = '#1a9641', `FALSE` = 'black'), guide = 'none') +
  scale_y_discrete(limits = levels(scores$name)) + scale_x_continuous(limits = c(0, 12), breaks = c(0, 1, 2, 4, 6, 8, 10)) +
  theme_bw(base_size = 12) + theme(axis.text.y = element_text(size = 10.5)) +
  labs(x = 'how far behind the best, in standard errors (line: one standard error)', y = NULL,
       title = 'c. Choice: the fewest coefficients within\none standard error of the best (green)',
       subtitle = sprintf('scored on withheld cells under %d km, all holdouts and months together;\nrows by number of coefficients; location (k): detail of the location term', CV_NEARBY_KM),
       caption = paste0('Errors weighted to the past\'s outside-range mixes.\n',
                        'Standard errors: a rule of thumb from resampling 5-degree blocks,\n',
                        'which never decide what is withheld.\n',
                        sprintf('Fragile: on distant cells the same model leads; simpler ones with a location term\nare %.1f to %.1f standard errors behind.',
                                min(far_se_behind), max(far_se_behind))))


figure = (panel_map | panel_triangle | panel_choice) + plot_layout(widths = c(1.1, 0.85, 1.3)) &
  theme(plot.caption = element_text(hjust = 0, size = 11))
figure = figure + plot_annotation(title = 'How the cross-validation samples its cells (protocol 2)',
                                  theme = theme(plot.title = element_text(size = 16, face = 'bold')))
for (type in c('pdf', 'png'))
  ggsave(path_figure(paths, 'diagnostics', paste0('cv_sampling.', type)), figure, width = 22, height = 9, dpi = 150)
run_finish(run)
