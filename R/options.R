#' Update chart options
#'
#' @param chart A chart created with [chartgpu()].
#' @param ... Any ChartGPU valid options,
#'  see [https://github.com/ChartGPU/ChartGPU/blob/main/docs/api/options.md](https://github.com/ChartGPU/ChartGPU/blob/main/docs/api/options.md)
#'
#' @returns A [chartgpu()] `htmlwidget` object.
#' @export
#'
#' @example examples/chartgpu_options.R
chartgpu_options <- function(chart, ...) {
  check_chart(chart)
  chart$x$options <- merge_options(
    x = chart$x$options,
    val = dropNulls(list(...))
  )
  if (!is.null(chart$x$options$series))
    chart$x$series_names <- get_series_names(chart$x$options$series)
  return(chart)
}


#' Update configuration of series
#'
#' @param chart A chart created with [chartgpu()].
#' @param name Name of the serie (name of the variable in the data used)
#' @param label Label for display.
#' @param color Color for the serie.
#' @param ... Other options.
#'
#' @returns A [chartgpu()] `htmlwidget` object.
#' @export
#'
#'
#' @example examples/chartgpu_serie.R
chartgpu_serie <- function(chart, name, label = NULL, color = NULL, ...) {
  check_chart(chart)
  stopifnot("`name` must be of length 1" = length(name) == 1)
  serie <- dropNulls(list(name = label, color = color, ...))
  if (is.data.frame(serie$data) || is.matrix(serie$data))
    serie$data <- parse_data(serie$data)
  idx <- which(chart$x$series_names == name)
  if (length(idx) < 1) {
    if (is.null(serie$data))
      stop(sprintf("Series '%s' not found, use `data` argument to create a new one.", name), call. = FALSE)
    serie$name <- serie$name %||% name
    serie$type <- serie$type %||% "line"
    idx <- length(chart$x$options$series) + 1
    chart$x$series_names[idx] <- name
    chart$x$options$series[[idx]] <- serie
  } else {
    stopifnot("Several series match `name`" = length(idx) == 1)
    chart$x$options$series[[idx]] <- merge_options(
      x = chart$x$options$series[[idx]],
      val = serie
    )
  }
  return(chart)
}


#' ChartGPU Theme
#'
#' @param chart A chart created with [chartgpu()].
#' @param palette Color palette to use.
#' @param ... Options for theme, see [https://github.com/ChartGPU/ChartGPU/blob/main/docs/api/themes.md](https://github.com/ChartGPU/ChartGPU/blob/main/docs/api/themes.md).
#'
#' @returns A [chartgpu()] `htmlwidget` object.
#' @export
#'
#' @name chartgpu-theme
#'
#' @example examples/chartgpu_theme.R
chartgpu_theme <- function(chart, palette = NULL, ...) {
  check_chart(chart)
  theme <- list(...)
  if (length(theme) > 0)
    chart$x$options$theme <- theme
  if (!is.null(palette))
    chart$x$options$palette <- list1(palette)
  return(chart)
}

#' @export
#'
#' @rdname chartgpu-theme
chartgpu_theme_light <- function(chart, palette = NULL) {
  check_chart(chart)
  chart$x$options$theme <- "light"
  if (!is.null(palette))
    chart$x$options$palette <- list1(palette)
  return(chart)
}

#' @export
#'
#' @rdname chartgpu-theme
chartgpu_theme_dark <- function(chart, palette = NULL) {
  check_chart(chart)
  chart$x$options$theme <- "dark"
  if (!is.null(palette))
    chart$x$options$palette <- list1(palette)
  return(chart)
}






#' ChartGPU Data Zoom
#'
#' @param chart A chart created with [chartgpu()].
#' @param type Type of zoom between : `"inside"` (with mouse) or `"slider"` (below chart) or both.
#' @param ... Options for zoom,
#'  see [https://github.com/ChartGPU/ChartGPU/blob/main/docs/api/options.md#data-zoom-configuration](https://github.com/ChartGPU/ChartGPU/blob/main/docs/api/options.md#data-zoom-configuration).
#'
#' @returns A [chartgpu()] `htmlwidget` object.
#' @export
#'
#' @example examples/chartgpu_zoom.R
chartgpu_zoom <- function(chart, type = c("inside", "slider"), ...) {
  check_chart(chart)
  type <- match.arg(type, several.ok = TRUE)
  dataZoom <- chart$x$options$dataZoom
  for (type_i in type) {
    if (length(dataZoom) < 1) {
      dataZoom <- list(list(type = type_i, ...))
    } else {
      types <- vapply(
        X = dataZoom,
        FUN = function(z) as.character(z$type %||% NA_character_),
        FUN.VALUE = character(1)
      )
      idx <- which(types == type_i)
      if (length(idx) >= 1) {
        idx <- idx[1]
        dataZoom[[idx]] <- list(type = type_i, ...)
      } else {
        dataZoom <- c(
          dataZoom,
          list(list(type = type_i, ...))
        )
      }
    }
  }
  chart$x$options$dataZoom <- dataZoom
  return(chart)
}






#' X-Axis Options
#'
#' @param chart A chart created with [chartgpu()].
#' @param ... Options for x-axis, `min` and `max` can be `Date` or `POSIXct` values,
#'  see [https://github.com/ChartGPU/ChartGPU/blob/main/docs/api/options.md#axis-configuration](https://github.com/ChartGPU/ChartGPU/blob/main/docs/api/options.md#axis-configuration).
#'
#' @returns A [chartgpu()] `htmlwidget` object.
#' @export
#'
#' @example examples/chartgpu_axis_x.R
chartgpu_axis_x <- function(chart, ...) {
  check_chart(chart)
  args <- dropNulls(list(...))
  # dates / date-times are converted to milliseconds, as expected by ChartGPU
  for (nm in intersect(c("min", "max"), names(args)))
    args[[nm]] <- to_js_time(args[[nm]])
  chart$x$options$xAxis <- merge_options(
    x = chart$x$options$xAxis,
    val = args
  )
  return(chart)
}


#' Y-Axis Options
#'
#' @param chart A chart created with [chartgpu()].
#' @param ... Options for y-axis,
#'  see [https://github.com/ChartGPU/ChartGPU/blob/main/docs/api/options.md#axis-configuration](https://github.com/ChartGPU/ChartGPU/blob/main/docs/api/options.md#axis-configuration).
#'
#' @returns A [chartgpu()] `htmlwidget` object.
#' @export
#'
#' @example examples/chartgpu_axis_y.R
chartgpu_axis_y <- function(chart, ...) {
  check_chart(chart)
  chart$x$options$yAxis <- merge_options(
    x = chart$x$options$yAxis,
    val = dropNulls(list(...))
  )
  return(chart)
}


