# plot_forcing_sensitivity.R: how far the period-by-period forcing moves when one assumption
# changes (issue #33; design 1 of the sensitivity-figure note, approved by Chris 2026-12-21).
#
# Columns: vegetation part, ice part, total (study-area mean, W m-2, HadGEM3 kernel). Top row:
# the flagship's forcing per period, oldest to youngest. Each row beneath is one family of
# sensitivity runs as alternative minus reference (above zero: warms more or cools less). Snow
# levels are set against the modern snow mix, not the flagship, so the amount of snow is kept
# apart from the change of method (modern mix minus all days, its own point). Kernels: total
# only, as the other kernels have no parts. Reads each run's forcing_by_period_variant_sensitivity.csv
# and the flagship's forcing_by_period.csv. Run by hand from the repository root:
#   Rscript tools/plotting/plot_forcing_sensitivity.R [output folder, default figures/diagnostics]

source('R/hindcast_comparison.R')   # open_run(), read_product()
source('R/calendar.R')              # period_labels()
source('R/forcing_comparison.R')    # forcing_difference()
library(ggplot2)
library(patchwork)

out_dir = commandArgs(trailingOnly = TRUE)[1]
if (is.na(out_dir)) out_dir = 'figures/diagnostics'

# --- the runs and the comparisons -------------------------------------------------------------
# Folders under ROOT; each label was checked against the folder's config_used.R.
ROOT       = '/home/expert/Documents/contracting/Andria/paleo-RF-verify'
FLAGSHIP   = '50649fb/.rundirs/full-run-dalton'   # loc100, all-days calibration, Dalton ice
MODERN_MIX = 'c0c8f13/.rundirs/snow-mixing'       # loc100, snowy and snow-free mixed by today's snow

# One row per point series: legend label, family (row of the figure), run, and its reference.
# A new experiment is one more line; a run whose folder does not exist yet is skipped, and a
# family with no runs (glacier albedo, so far) has no row.
comparisons = data.frame(matrix(ncol = 4, byrow = TRUE, dimnames = list(NULL, c('label', 'family', 'run', 'reference')), c(
  'No snow minus modern mix',        'Snow',          '85057e2/.rundirs/loc100-snowfree-full', MODERN_MIX,
  'Full snow minus modern mix',      'Snow',          '0072f5b/.rundirs/all-snowy',            MODERN_MIX,
  # 'Snow x0.75 minus modern mix',   'Snow',          '<run folder>',                          MODERN_MIX,
  # 'Snow x1.25 minus modern mix',   'Snow',          '<run folder>',                          MODERN_MIX,
  'Modern mix minus all days (change of method)', 'Snow', MODERN_MIX,                          FLAGSHIP,
  'Simpler model minus flagship',    'Model and ice', '8c6a993/.rundirs/loc12-full',           FLAGSHIP,
  'NADI-1 ice minus flagship',       'Model and ice', '50649fb/.rundirs/full-run-nadi1',       FLAGSHIP)))
KERNELS = c(cam5 = 'CAM5 minus HadGEM3', cack = 'CACK minus HadGEM3')   # flagship, total only
FAMILIES = c('Snow', 'Model and ice', 'Glacier albedo', 'Kernel')       # order of the rows
PARTS = c(veg_part = 'Vegetation part', ice_part = 'Ice part', veg_ice_parts = 'Total')

present = dir.exists(file.path(ROOT, comparisons$run))
if (!all(present)) cat('skipped, no run folder yet:', paste(comparisons$label[!present], collapse = '; '), '\n')
comparisons = comparisons[present, ]

# --- reading ------------------------------------------------------------------------------------
# A run's three parts; the parts must add up to the total, or the run's tables are not what the
# figure assumes.
read_parts = function(dir) {
  rows = read_product(open_run(file.path(ROOT, dir), fill_missing = TRUE), 'forcing_variant_sensitivity', reader = read.csv)
  rows = rows[rows$variant %in% names(PARTS), ]
  rows$part = PARTS[rows$variant]
  value = function(part) rows$domain_mean[rows$part == part][order(rows$period[rows$part == part])]
  gap = max(abs(value('Vegetation part') + value('Ice part') - value('Total')))
  cat(sprintf('%-40s largest |vegetation + ice - total| = %.1e W m-2\n', dir, gap))
  if (gap > 1e-9) stop(dir, ': vegetation and ice parts do not add up to the total', call. = FALSE)
  rows
}
runs = unique(c(FLAGSHIP, comparisons$run, comparisons$reference))
parts = setNames(lapply(runs, read_parts), runs)

flagship = open_run(file.path(ROOT, FLAGSHIP), fill_missing = TRUE)
periods = rev(period_labels(flagship$cfg$analysis$coarse$ages))   # oldest first
by_kernel = read_product(flagship, 'forcing_by_period', reader = read.csv)
by_kernel$part = 'Total'

# --- the differences ----------------------------------------------------------------------------
differences = do.call(rbind, c(
  lapply(seq_len(nrow(comparisons)), function(i) cbind(
    forcing_difference(parts[[comparisons$reference[i]]], parts[[comparisons$run[i]]]),
    label = comparisons$label[i], family = comparisons$family[i])),
  lapply(names(KERNELS), function(k) cbind(
    forcing_difference(by_kernel[by_kernel$kernel == 'hadgem', ], by_kernel[by_kernel$kernel == k, ]),
    label = KERNELS[[k]], family = 'Kernel'))))
differences$period = factor(differences$period, periods)
differences$part = factor(differences$part, PARTS)
print(round(ftable(tapply(differences$difference, differences[c("label", "part", "period")], sum), row.vars = 1:2), 3))

reference = parts[[FLAGSHIP]]
reference$period = factor(reference$period, periods)
reference$part = factor(reference$part, PARTS)

# --- drawing ------------------------------------------------------------------------------------
theme_set(theme_bw(base_size = 10))
UNITS = 'W m-2'   # plain ASCII: the pdf device cannot draw a superscript minus or an en dash
SHAPES = c(16, 1, 17, 2, 15, 0, 18, 5)   # filled and open pairs: tell apart in greyscale
period_axis = function(show) scale_x_discrete(labels = sub(' ka', '', gsub(' - ', '-', periods)), drop = FALSE,
                                              name = if (show) 'Period (ka), oldest to youngest' else NULL)
hide_x = theme(axis.text.x = element_blank(), axis.ticks.x = element_blank())

# Ice and total share one y scale in each row, so their sizes compare; vegetation, an order of
# magnitude smaller, keeps its own.
shared_limits = function(values, parts) range(0, values[parts != 'Vegetation part'])

bar_panel = function(part, limits) {
  rows = reference[reference$part == part, ]
  ggplot(rows, aes(period, domain_mean, fill = domain_mean >= 0)) +
    geom_col(width = 0.75, show.legend = FALSE) + geom_hline(yintercept = 0) +
    geom_text(aes(label = formatC(domain_mean, digits = 2, format = 'fg'), vjust = ifelse(domain_mean >= 0, -0.4, 1.3)), size = 2.8) +
    scale_fill_manual(values = c(`TRUE` = '#c0504d', `FALSE` = '#4f81bd')) +
    scale_y_continuous(limits = limits, expand = expansion(mult = 0.15)) +
    period_axis(FALSE) + hide_x +
    labs(title = part, y = if (part == 'Vegetation part') paste0('Flagship forcing\n(', UNITS, ')') else NULL)
}

difference_panel = function(rows, limits, y_title, show_x, shapes, family) {
  ggplot(rows, aes(period, difference, shape = label)) +
    geom_hline(yintercept = 0, linewidth = 0.6, colour = 'grey40') +
    geom_point(position = position_dodge(width = 0.6), size = 2.2) +
    scale_shape_manual(values = shapes, breaks = names(shapes), name = family) +
    scale_y_continuous(limits = limits, expand = expansion(mult = 0.1)) +
    period_axis(show_x) + (if (show_x) theme(axis.text.x = element_text(angle = 45, hjust = 1)) else hide_x) +
    labs(y = y_title)
}

families = intersect(FAMILIES, differences$family)
# The x axis is labelled once, under the lowest panel of each column.
lowest_family = sapply(unname(PARTS), function(part) tail(intersect(families, differences$family[differences$part == part]), 1))
panels = lapply(PARTS, function(part) bar_panel(part, if (part != 'Vegetation part') shared_limits(reference$domain_mean, reference$part)))
for (family in families) {
  rows = differences[differences$family == family, ]
  labels = unique(rows$label)
  shapes = setNames(SHAPES[seq_along(labels)], labels)
  limits = shared_limits(rows$difference, rows$part)
  drawn = intersect(PARTS, rows$part)
  for (part in PARTS) {
    panels[[length(panels) + 1]] = if (!part %in% drawn) plot_spacer() else
      difference_panel(rows[rows$part == part, ], if (part != 'Vegetation part') limits, show_x = family == lowest_family[[part]],
                       shapes = shapes, family = family,
                       y_title = if (part == drawn[1]) paste0(family, '\ndifference (', UNITS, ')') else NULL)
  }
}

figure = wrap_plots(panels, ncol = 3, guides = 'collect') +
  plot_annotation(caption = paste('Top: flagship run (more flexible model, all-days calibration, Dalton ice), study-area mean, HadGEM3 kernel.',
                                  'Below: alternative minus reference; above zero = the alternative warms more or cools less.', sep = '\n')) &
  theme(legend.position = 'right', legend.justification = 'left')
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
height = 2.6 + 2.2 * length(families)
for (type in c('pdf', 'png')) ggsave(file.path(out_dir, paste0('forcing_sensitivity.', type)), figure, width = 13, height = height, dpi = 150)
cat('written:', file.path(out_dir, 'forcing_sensitivity.{pdf,png}'), '\n')
