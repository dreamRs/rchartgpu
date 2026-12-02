
#' Legend Options
#'
#' Show or hide the legend, set its position and reserve space for it around the plot area.
#'
#' @param chart A chart created with [chartgpu()].
#' @param show Show or hide the legend.
#' @param position Position of the legend: `"right"` (top right corner), `"top"`, `"bottom"` or `"left"`.
#' @param reserve_space If `TRUE` (default), the margin of the plot area on the side of the legend is increased
#'  so that the legend does not overlap axis labels or data. If `FALSE`, the legend is drawn over the chart.
#' @param space Space to reserve for the legend, in pixels. By default, it is estimated from
#'  the position of the legend and the length of the series labels.
#' @param ... Other legend options passed to ChartGPU,
#'  see [https://github.com/ChartGPU/ChartGPU/blob/main/docs/api/options.md](https://github.com/ChartGPU/ChartGPU/blob/main/docs/api/options.md).
#'
#' @details
#' Space is added to the margin defined in the `grid` option (or to the default margin of ChartGPU),
#' and computed when the chart is rendered, so labels set afterwards with [chartgpu_serie()] are taken into account.
#'
#' Clicking on an item of the legend hides or shows the corresponding series.
#'
#' @returns A [chartgpu()] `htmlwidget` object.
#' @export
#'
#' @example examples/chartgpu_legend.R
chartgpu_legend <- function(chart,
                            show = TRUE,
                            position = c("right", "top", "bottom", "left"),
                            reserve_space = TRUE,
                            space = NULL,
                            ...) {
  check_chart(chart)
  position <- match.arg(position)
  stopifnot(
    "`show` must be TRUE or FALSE" = isTRUE(show) || isFALSE(show),
    "`space` must be a single number" = is.null(space) || (is.numeric(space) && length(space) == 1)
  )
  chart$x$options$legend <- merge_options(
    x = chart$x$options$legend,
    val = dropNulls(list(show = show, position = position, ...))
  )
  chart$x$legend_space <- if (show && isTRUE(reserve_space)) list(space = space) else NULL
  return(chart)
}


# Default margins of the plot area in ChartGPU (see `defaultGrid` in ChartGPU source)
default_grid <- list(left = 60, right = 20, top = 40, bottom = 40)

legend_labels <- function(series) {
  unlist(lapply(
    X = series,
    FUN = function(s) {
      if (identical(s$type, "pie")) {
        vapply(s$data, function(slice) as.character(slice$name %||% ""), character(1))
      } else {
        as.character(s$name %||% "")
      }
    }
  ))
}

estimate_legend_space <- function(series, position) {
  if (position %in% c("top", "bottom")) {
    # one row of items
    return(35)
  }
  # vertical list of items: color box + label (~6px per character) + padding
  labels <- legend_labels(series)
  n <- max(c(nchar(labels), 0))
  ceiling(36 + 6 * n + 8)
}

# preRenderHook: increase grid margin to leave room for the legend
legend_layout <- function(widget) {
  layout <- widget$x$legend_space
  widget$x$legend_space <- NULL
  if (is.null(layout))
    return(widget)
  legend <- widget$x$options$legend
  if (isFALSE(legend$show))
    return(widget)
  position <- legend$position %||% "right"
  space <- layout$space %||% estimate_legend_space(widget$x$options$series, position)
  grid <- widget$x$options$grid
  if (!is_named_list(grid))
    grid <- list()
  grid[[position]] <- (grid[[position]] %||% default_grid[[position]]) + space
  widget$x$options$grid <- grid
  return(widget)
}
