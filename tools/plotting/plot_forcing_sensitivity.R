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

source('R/hindcast_comparison.R')   # open_run(), read_product(), add_differences()
source('R/calendar.R')              # period_labels()
library(ggplot2)
library(patchwork)

out_dir = commandArgs(trailingOnly = TRUE)[1]
if (is.na(out_dir)) out_dir = 'figures/diagnostics'

# --- the runs and the comparisons -------------------------------------------------------------
# Folders under ROOT; each label was checked against the folder's config_used.R.
ROOT       = '/home/expert/Documents/contracting/Andria/paleo-RF-verify'
FLAGSHIP   = '50649fb/.rundirs/full-run-dalton'   # loc100, all-days calibration, Dalton ice
MODERN_MIX = 'c0c8f13/.rundirs/snow-mixing'       # loc100, snowy and snow-free mixed by today's snow

# One row per point series: legend label, family, run and its reference. The rows of the figure
# follow the order of the families here, and the legend the order of the labels. Kernel rows
# name kernels in the flagship's forcing_by_period.csv rather than run folders.
comparisons = data.frame(matrix(ncol = 4, byrow = TRUE, dimnames = list(NULL, c('label', 'family', 'run', 'reference')), c(
  'No snow minus modern mix',             'Snow',          '85057e2/.rundirs/loc100-snowfree-full', MODERN_MIX,
  "Today's snow x0.75 minus modern mix",  'Snow',          '72d464e/.rundirs/snow-scale-075',       MODERN_MIX,
  "Today's snow x1.25 minus modern mix",  'Snow',          '72d464e/.rundirs/snow-scale-125',       MODERN_MIX,
  'Full snow minus modern mix',           'Snow',          '0072f5b/.rundirs/all-snowy',            MODERN_MIX,
  'Modern mix minus all days (change of method)', 'Snow',  MODERN_MIX,                              FLAGSHIP,
  'CAM5 minus HadGEM3',                   'Kernel',        'cam5',                                  'hadgem',
  'CACK minus HadGEM3',                   'Kernel',        'cack',                                  'hadgem',
  'Simpler model minus flagship',         'Model and ice', '8c6a993/.rundirs/loc12-full',           FLAGSHIP,
  'NADI-1 ice minus flagship',            'Model and ice', '50649fb/.rundirs/full-run-nadi1',       FLAGSHIP)))
PARTS = c(veg_part = 'Vegetation part', ice_part = 'Ice part', veg_ice_parts = 'Total')

# --- reading ------------------------------------------------------------------------------------
# fill_missing: the older run configurations predate the snow settings; the figure reads only
# their period ages and forcing tables.
open_folder = function(dir) open_run(file.path(ROOT, dir), fill_missing = TRUE)
flagship = open_folder(FLAGSHIP)
periods = rev(period_labels(flagship$cfg$analysis$coarse$ages))   # oldest first

# Periods oldest first and parts in column order, as factor levels.
in_order = function(rows) {
  rows$period = factor(rows$period, periods)
  rows$part = factor(rows$part, PARTS)
  rows
}

# A run's three parts; the parts must add up to the total, or the run's tables are not what the
# figure assumes.
read_parts = function(dir) {
  rows = read_product(open_folder(dir), 'forcing_variant_sensitivity', reader = read.csv)
  rows = rows[rows$variant %in% names(PARTS), ]
  rows$part = PARTS[rows$variant]
  rows = in_order(rows)
  value = tapply(rows$domain_mean, rows[c('period', 'part')], sum)
  gap = max(abs(value[, 'Vegetation part'] + value[, 'Ice part'] - value[, 'Total']))
  cat(sprintf('%-40s largest |vegetation + ice - total| = %.1e W m-2\n', dir, gap))
  if (!(gap <= 1e-9)) stop(dir, ': vegetation and ice parts do not add up to the total', call. = FALSE)
  rows
}
kernel = comparisons$family == 'Kernel'
runs = unique(c(FLAGSHIP, comparisons$run[!kernel], comparisons$reference[!kernel]))
by_kernel = read_product(flagship, 'forcing_by_period', reader = read.csv)
by_kernel$part = 'Total'
tables = c(setNames(lapply(runs, read_parts), runs), split(in_order(by_kernel), by_kernel$kernel))

# --- the differences ----------------------------------------------------------------------------
# Alternative minus reference, matched by period and part (add_differences(), tested). The
# forcing tables' area_m2 is the area of every cell in the table, with or without a value, so
# equal areas show that both tables hold the same set of cells, not that their means rest on the
# same cells with values.
difference = function(reference, alternative) {
  both = add_differences(rbind(cbind(reference, run = 'reference'), cbind(alternative, run = 'alternative')),
                         by = c('period', 'part'), columns = c('domain_mean', 'area_m2'), baseline = 'reference')
  if (any(both$area_m2_difference != 0)) stop('the two runs have different study areas', call. = FALSE)
  both = both[both$run == 'alternative', ]
  data.frame(period = both$period, part = both$part, difference = both$domain_mean_difference)
}
differences = do.call(rbind, lapply(seq_len(nrow(comparisons)), function(i) with(comparisons[i, ], cbind(
  difference(tables[[reference]], tables[[run]]), label = label, family = family))))
print(round(ftable(tapply(differences$difference, differences[c('label', 'part', 'period')], sum), row.vars = 1:2), 3))
reference = tables[[FLAGSHIP]]

# --- drawing ------------------------------------------------------------------------------------
theme_set(theme_bw(base_size = 10))
UNITS = 'W m-2'   # plain ASCII: the pdf device cannot draw a superscript minus or an en dash
# Filled and open pairs, then the triangle: told apart in greyscale. Snow uses all five in its
# label order, least to most snow and the change of method last.
SHAPES = c(16, 1, 0, 15, 17)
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

families = unique(differences$family)
panels = lapply(PARTS, function(part) bar_panel(part, if (part != 'Vegetation part') shared_limits(reference$domain_mean, reference$part)))
for (family in families) {
  rows = differences[differences$family == family, ]
  labels = unique(rows$label)
  shapes = setNames(SHAPES[seq_along(labels)], labels)
  limits = shared_limits(rows$difference, rows$part)
  drawn = intersect(PARTS, rows$part)
  for (part in PARTS) {
    panels[[length(panels) + 1]] = if (!part %in% drawn) plot_spacer() else
      difference_panel(rows[rows$part == part, ], if (part != 'Vegetation part') limits, show_x = family == tail(families, 1),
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
