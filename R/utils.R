
#' @importFrom rlang %||%
NULL

list1 <- function(x){
  if (length(x) == 1) {
    list(x)
  } else {
    x
  }
}

dropNulls <- function(x) {
  x[!vapply(x, is.null, FUN.VALUE = logical(1))]
}

check_chart <- function(chart) {
  if (!inherits(chart, "chartgpu"))
    stop("`chart` must have been created with `chartgpu()`", call. = FALSE)
  invisible(chart)
}

is_named_list <- function(x) {
  is.list(x) && !is.data.frame(x) && !is.null(names(x)) && all(nzchar(names(x)))
}

# Recursive merge of options: named lists are merged,
# everything else (unnamed lists like `series` or `dataZoom`, data, vectors) is replaced.
# (utils::modifyList() silently ignores unnamed elements)
merge_options <- function(x, val) {
  if (!is.list(x) || is.data.frame(x))
    x <- list()
  for (nm in names(val)) {
    if (is_named_list(x[[nm]]) && is_named_list(val[[nm]])) {
      x[[nm]] <- merge_options(x[[nm]], val[[nm]])
    } else {
      x[nm] <- list(val[[nm]])
    }
  }
  x
}

get_series_names <- function(series) {
  vapply(
    X = series,
    FUN = function(s) as.character(s$name %||% NA_character_),
    FUN.VALUE = character(1)
  )
}

# Convert dates/times to milliseconds since epoch
to_js_time <- function(x) {
  if (inherits(x, "Date"))
    x <- as.numeric(x) * 24 * 60 * 60 * 1000
  if (inherits(x, "POSIXt"))
    x <- as.numeric(as.POSIXct(x)) * 1000
  x
}

is_time <- function(x) {
  inherits(x, c("Date", "POSIXt"))
}

# Prepare data for ChartGPU: an array of points ([[x, y], [x, y], ...]).
# A numeric matrix produces the same JSON as an unnamed data.frame
# serialized by rows but is faster to serialize with large data.
parse_data <- function(data) {
  data <- as.data.frame(data)
  data[] <- lapply(X = data, FUN = to_js_time)
  if (all(vapply(data, is.numeric, logical(1)))) {
    data <- as.matrix(data)
    dimnames(data) <- NULL
  } else {
    data <- unname(data)
  }
  return(data)
}

eval_mapping <- function(mapping, data) {
  lapply(
    X = mapping,
    FUN = function(m) {
      if (is.character(m) && length(m) == 1) {
        data[[m]]
      } else {
        rlang::eval_tidy(m, data = data)
      }
    }
  )
}

# Variable used on the x-axis
get_x <- function(data, mapping = NULL) {
  if (is.null(mapping$x)) {
    data[[1]]
  } else {
    eval_mapping(list(mapping$x), data)[[1]]
  }
}

#' @importFrom rlang eval_tidy as_label
make_serie <- function(data, mapping = NULL, type = NULL) {
  data <- as.data.frame(data)
  type <- type %||% "line"
  if (is.null(mapping)) {
    lapply(
      X = colnames(data)[-1],
      FUN = function(nm) {
        list(
          data = parse_data(data[c(colnames(data)[1], nm)]),
          type = type,
          name = nm
        )
      }
    )
  } else {
    if (is.null(mapping$x) || is.null(mapping$y))
      stop("`mapping` must contain at least `x` and `y` aesthetics.", call. = FALSE)
    mapdata <- eval_mapping(mapping, data)
    colour <- mapdata$colour %||% mapdata$color
    mapdata$colour <- NULL
    mapdata$color <- NULL
    # x and y first, then other aesthetics if any
    mapdata <- mapdata[c("x", "y", setdiff(names(mapdata), c("x", "y")))]
    seriesdata <- as.data.frame(mapdata)
    if (is.null(colour)) {
      list(
        list(
          data = parse_data(seriesdata),
          type = type,
          name = rlang::as_label(mapping$y)
        )
      )
    } else {
      if (is.numeric(colour) && length(unique(colour)) > 50) {
        stop(
          "`colour` aesthetic must be a discrete variable ",
          "(one series is created for each unique value).",
          call. = FALSE
        )
      }
      seriesdata <- split(x = seriesdata, f = colour)
      lapply(
        X = names(seriesdata),
        FUN = function(nm) {
          list(
            data = parse_data(seriesdata[[nm]]),
            type = type,
            name = nm
          )
        }
      )
    }
  }
}
