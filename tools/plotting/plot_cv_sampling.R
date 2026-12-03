# plot_cv_sampling.R: the pictures for slide 1 of the cross-validation explainer deck, drawn from a
# finished protocol 2 run (docs/cc/2026-11-06_cv_protocol_v2.md; deck design:
# docs/cc/2026-12-03_cv_explainer_deck_design_codex_gpt6astra.md).
#
# WHY (Chris, 3 December 2026, for Andria): so she can see which cells each holdout keeps back and
# why. The earlier one-page figure drew the cover triangle for one holdout only, which made the
# withholding look one-sided; here all three holdouts are drawn side by side, with the map for one
# of them (April, direction 2) as the example of where held-back cells lie.
# A diagnostic, not a pipeline step; run from the repository root:
#   Rscript tools/plotting/plot_cv_sampling.R
# Writes, in figures/diagnostics/:
#   cv_triangles.pdf/.png  April cover triangles for holdouts d1, d2 and d3, one shared legend
#   cv_map.pdf/.png        April map of holdout d2: training and held-back cells

# The finished run it reads (read only): protocol 2's holdouts.
RUN_DIR = '/home/expert/Documents/contracting/Andria/paleo-RF-verify/1d31cfc/.rundirs/cv2-holdouts'
MONTH   = 'apr'
MAP_HOLDOUT = 'd2'

# Plain words for each direction. Checked against the saved angles (printed below as the change in
# each cover per unit step): d1 -69 degrees, d2 17 degrees, d3 157 degrees.
DIRECTION_WORDS = c(d1 = 'Less evergreen,\nmore summergreen',
                    d2 = 'Less open land,\nmore summergreen',
                    d3 = 'Less summergreen,\nmore open land')

source('tools/cross_validate_albedo.R')   # protocol 2's helpers; its command-line block does not run
source('R/map_helpers.R')
run   = run_begin('plot_cv_sampling')
paths = run$paths
library(ggplot2)
library(patchwork)

holdouts = readRDS(cv_file(RUN_DIR, 'holdouts.rds'))
cal      = readRDS(file.path(RUN_DIR, 'data', 'calibration_modern_lct_interp_bluesky.RDS'))
rows     = complete_rows(cal, MONTH)
fmt      = function(v) format(v, big.mark = ',')

# The direction's angle on the triangle (px = ST + ET/2, py = ET * sqrt(3)/2) as a change in each
# cover, printed so the words above can be checked against the saved run.
directions = holdouts$directions
rad = directions$angle * pi / 180
d_et = sin(rad) * 2 / sqrt(3); d_st = cos(rad) - d_et / 2
print(data.frame(directions['direction'], angle = round(directions$angle, 1),
                 open_land = round(-d_et - d_st, 2), evergreen = round(d_et, 2), summergreen = round(d_st, 2)))

colours = c(training = 'grey70', nearby = '#e66101', distant = '#5e3c99')
role_labels = c(training = 'training',
                nearby = sprintf('held back, under %d km from training', CV_NEARBY_KM),
                distant = sprintf('held back, %d km or more', CV_NEARBY_KM))

# One holdout's April cells, training rows exactly as the fits took them
# (tools/cross_validate_albedo.R, stage_fit), held-back cells split by distance from training.
holdout_cells = function(holdout) {
  training = cal[rows & !membership_for(holdouts, cal, holdout), ]
  withheld = holdouts$validation[holdouts$validation$holdout == holdout & holdouts$validation$month == MONTH, ]
  withheld = cbind(withheld[c('x', 'y', 'km')], cal[withheld$calibration_row, c('OL', 'ET', 'ST')])
  withheld$role = ifelse(withheld$km < CV_NEARBY_KM, 'nearby', 'distant')
  cells = rbind(data.frame(training[c('x', 'y', 'OL', 'ET', 'ST')], role = 'training'),
                withheld[c('x', 'y', 'OL', 'ET', 'ST', 'role')])
  cells$role = factor(cells$role, names(colours))
  n = table(cells$role)
  cat(holdout, ': ', fmt(nrow(withheld)), ' held back of ', fmt(sum(rows)), '; training ', fmt(n[['training']]),
      ', held back near ', fmt(n[['nearby']]), ', far ', fmt(n[['distant']]), '\n', sep = '')
  list(cells = cells, training = training, n = n)
}
holdout_data = lapply(setNames(directions$direction, directions$direction), holdout_cells)

# --- the cover triangles -----------------------------------------------------------------------
frame = data.frame(px = c(0, 1, 0.5, 0), py = c(0, 0, sqrt(3) / 2, 0))
full_hull = training_hull(cal[rows, ])
triangle_panel = function(holdout) {
  d = holdout_data[[holdout]]
  angle = directions$angle[directions$direction == holdout] * pi / 180
  start = colMeans(cover_triangle_xy(d$training))
  arrow_xy = data.frame(x = start[1], y = start[2], xend = start[1] + 0.3 * cos(angle), yend = start[2] + 0.3 * sin(angle))
  cells_xy = cbind(cover_triangle_xy(d$cells), role = d$cells$role)
  ggplot() +
    geom_path(aes(px, py), frame, colour = 'grey40') +
    geom_point(aes(px, py, colour = role), cells_xy[order(cells_xy$role), ], size = 0.8) +
    scale_colour_manual(values = colours, labels = role_labels, name = NULL, drop = FALSE) +
    guides(colour = guide_legend(override.aes = list(size = 4))) +
    geom_path(aes(px, py), full_hull, colour = 'grey40', linetype = 'dashed', linewidth = 0.5) +
    geom_path(aes(px, py), training_hull(d$training), colour = 'black', linewidth = 0.9) +
    geom_segment(aes(x, y, xend = xend, yend = yend), arrow_xy, linewidth = 1.2, arrow = arrow(length = unit(0.3, 'cm'))) +
    annotate('text', x = c(0.06, 0.94, 0.5), y = c(-0.07, -0.07, 0.93), size = 5,
             label = c('open land', 'summergreen', 'evergreen')) +
    coord_equal(clip = 'off') + theme_void(base_size = 15) +
    theme(plot.title = element_text(face = 'bold', hjust = 0.5), plot.subtitle = element_text(hjust = 0.5),
          plot.margin = margin(5, 40, 20, 40)) +
    labs(title = sprintf('%s. %s', sub('d', '', holdout), DIRECTION_WORDS[[holdout]]),
         subtitle = sprintf('%s training, %s near, %s far', fmt(d$n[['training']]), fmt(d$n[['nearby']]), fmt(d$n[['distant']])))
}
triangles = wrap_plots(lapply(directions$direction, triangle_panel), nrow = 1) +
  plot_layout(guides = 'collect') +
  plot_annotation(caption = 'April. Dashed: range of all modern cells; solid: range of the training cells left; arrow: the direction held back.',
                  theme = theme(plot.caption = element_text(size = 14, hjust = 0.5))) &
  theme(legend.position = 'bottom', legend.text = element_text(size = 15))

# --- the map, one holdout ----------------------------------------------------------------------
window = run$cfg$presentation$map_windows$diagnostics
land = prepare_boundaries(read_input(run, path_file(paths, 'boundaries_ll')), window)
map = ggplot() + geom_tile(aes(x, y, fill = role), holdout_data[[MAP_HOLDOUT]]$cells) +
  scale_fill_manual(values = colours, labels = role_labels, name = NULL) + guides(fill = guide_legend(ncol = 1)) +
  boundary_layers(land, window, colour = 'grey30', linewidth = 0.15) +
  theme_bw(base_size = 14) + theme(legend.position = 'bottom', legend.text = element_text(size = 14)) +
  labs(x = NULL, y = NULL, title = sprintf('April, direction %s: where cells are held back', sub('d', '', MAP_HOLDOUT)))

for (type in c('pdf', 'png')) {
  ggsave(path_figure(paths, 'diagnostics', paste0('cv_triangles.', type)), triangles, width = 12.67, height = 4.67, dpi = 150)
  ggsave(path_figure(paths, 'diagnostics', paste0('cv_map.', type)), map, width = 7.33, height = 5.33, dpi = 150)
}
run_finish(run)
