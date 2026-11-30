#' Pie Chart with ChartGPU
#'
#' @param data A `data.frame`.
#' @param name Series name shown in the tooltip.
#' @param radius Length-2 list `list(inner, outer)`, e.g. `list(0, "72%")`
#'  (use a list to mix numbers and percentages).
#' @param center Length-2 list for the chart centre, e.g. `list("50%", "50%")`.
#' @param start_angle Starting angle in degrees (default 90 = top).
#' @param mapping Aesthetics mapping created with [aes()] (`label`, `value` and optionally `color`),
#'  or a list of column names. Default to first, second and third column.
#' @param ... Additional parameters passed to [chartgpu()].
#' @inheritParams chartgpu
#' @inheritParams htmlwidgets::createWidget
#'
#' @returns A [chartgpu()] `htmlwidget` object.
#' @export
#'
#' @example examples/chartgpu_pie.R
piegpu <- function(data,
                   mapping     = NULL,
                   name        = NULL,
                   radius      = list(0, "72%"),
                   center      = list("50%", "50%"),
                   start_angle = 90,
                   ...,
                   width       = NULL,
                   height      = NULL,
                   elementId   = NULL) {

  data <- as.data.frame(data)
  if (is.null(mapping)) {
    nms <- colnames(data)
    mapping <- list(
      label = nms[1],
      value = nms[2],
      colour = if (length(nms) >= 3) nms[3] else NULL
    )
  }
  if (!is.null(mapping$color)) {
    mapping$colour <- mapping$color
    mapping$color <- NULL
  }
  if (is.null(mapping$label) || is.null(mapping$value))
    stop("`mapping` must contain `label` and `value` aesthetics.", call. = FALSE)
  mapdata <- eval_mapping(dropNulls(mapping), data)

  slices <- lapply(seq_len(nrow(data)), function(i) {
    s <- list(name  = as.character(mapdata$label[i]),
              value = mapdata$value[i])
    if (!is.null(mapdata$colour) && !is.na(mapdata$colour[i]))
      s$color <- mapdata$colour[i]
    s
  })

  serie <- dropNulls(list(
    type       = "pie",
    name       = name,
    data       = slices,
    radius     = as.list(radius),
    center     = as.list(center),
    startAngle = start_angle
  ))

  chartgpu(
    data = list(
      series = list(serie),
      xAxis  = list(type = "value", min = 0, max = 1, tickLength = 0, name = ""),
      yAxis  = list(type = "value", min = 0, max = 1, tickLength = 0, name = "")
    ),
    ...,
    width     = width,
    height    = height,
    elementId = elementId
  )
}

#' Donut Chart with ChartGPU
#'
#' @param data A `data.frame`.
#' @param name Series name shown in the tooltip.
#' @param radius Length-2 list `list(inner, outer)`, e.g. `list("40%", "72%")`.
#' @param center Length-2 list for the chart centre, e.g. `list("50%", "50%")`.
#' @param start_angle Starting angle in degrees (default 90 = top).
#' @param mapping Aesthetics mapping created with [aes()] (`label`, `value` and optionally `color`),
#'  or a list of column names. Default to first, second and third column.
#' @param ... Additional parameters passed to [chartgpu()].
#' @inheritParams chartgpu
#' @inheritParams htmlwidgets::createWidget
#'
#' @returns A [chartgpu()] `htmlwidget` object.
#' @export
#'
#' @example examples/chartgpu_pie.R
donutgpu <- function(data,
                     mapping     = NULL,
                     name        = NULL,
                     radius      = list("40%", "72%"),
                     center      = list("50%", "50%"),
                     start_angle = 90,
                     ...,
                     width       = NULL,
                     height      = NULL,
                     elementId   = NULL) {
  piegpu(
    data        = data,
    mapping     = mapping,
    name        = name,
    radius      = radius,
    center      = center,
    start_angle = start_angle,
    ...,
    width       = width,
    height      = height,
    elementId   = elementId
  )
}
