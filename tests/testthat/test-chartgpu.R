series_data <- function(chart, i = 1) chart$x$options$series[[i]]$data

test_that("chartgpu() works with a data.frame without mapping", {
  chart <- chartgpu(ggplot2::economics[, c("date", "psavert", "uempmed")])
  expect_s3_class(chart, "chartgpu")
  expect_length(chart$x$options$series, 2)
  expect_identical(chart$x$series_names, c("psavert", "uempmed"))
  expect_identical(chart$x$options$xAxis$type, "time")
  expect_true(is.matrix(series_data(chart)))
  expect_identical(ncol(series_data(chart)), 2L)
})

test_that("chartgpu() works with a data.table", {
  skip_if_not_installed("data.table")
  dt <- data.table::as.data.table(ggplot2::economics[, c("date", "psavert", "uempmed")])
  chart <- chartgpu(dt)
  expect_length(chart$x$options$series, 2)
  expect_identical(ncol(series_data(chart)), 2L)
})

test_that("time axis is detected from mapped x variable", {
  chart <- chartgpu(ggplot2::economics[, c("pce", "date")], aes(date, pce))
  expect_identical(chart$x$options$xAxis$type, "time")
  df <- data.frame(value = 1:3, time = as.POSIXlt("2026-01-01", tz = "UTC") + 0:2)
  chart <- chartgpu(df, aes(time, value))
  expect_identical(chart$x$options$xAxis$type, "time")
  expect_equal(series_data(chart)[1, 1], as.numeric(as.POSIXct("2026-01-01", tz = "UTC")) * 1000)
})

test_that("mapping with expression and colour", {
  chart <- chartgpu(ggplot2::economics, aes(date, psavert * 100))
  expect_identical(chart$x$series_names, "psavert * 100")
  chart <- scattergpu(ggplot2::mpg, aes(cty, hwy, color = drv))
  expect_identical(chart$x$series_names, c("4", "f", "r"))
  expect_identical(chart$x$options$series[[1]]$type, "scatter")
  expect_error(scattergpu(ggplot2::diamonds, aes(carat, price, color = price)), "discrete")
})

test_that("chartgpu_serie() works with mapping", {
  chart <- chartgpu(ggplot2::economics, aes(date, psavert)) |>
    chartgpu_serie("psavert", label = "Savings", color = "#b22222")
  expect_length(chart$x$options$series, 1)
  expect_identical(chart$x$options$series[[1]]$name, "Savings")
  expect_identical(chart$x$options$series[[1]]$color, "#b22222")
})

test_that("chartgpu_serie() replaces or adds data", {
  chart <- chartgpu(data.frame(x = 1:3, a = 1:3)) |>
    chartgpu_serie("a", data = data.frame(x = 1:3, a = 7:9))
  expect_equal(series_data(chart)[, 2], c(7, 8, 9))

  chart <- chartgpu() |>
    chartgpu_serie("sin", data = data.frame(x = 1:3, y = 4:6)) |>
    chartgpu_serie("cos", type = "area", data = data.frame(x = 1:3, y = 4:6))
  expect_identical(chart$x$series_names, c("sin", "cos"))
  expect_identical(chart$x$options$series[[1]]$name, "sin")
  expect_identical(chart$x$options$series[[2]]$type, "area")

  expect_error(chartgpu_serie(chart, "unknown", color = "red"), "not found")
})

test_that("chartgpu_options() merges named options and replaces unnamed ones", {
  chart <- chartgpu(ggplot2::economics[, c("date", "psavert")]) |>
    chartgpu_options(xAxis = list(name = "Date"), animation = FALSE)
  expect_identical(chart$x$options$xAxis, list(type = "time", name = "Date"))
  expect_false(chart$x$options$animation)

  chart <- chart |>
    chartgpu_options(series = list(list(type = "line", name = "new", data = list())))
  expect_identical(chart$x$options$series[[1]]$name, "new")
  expect_identical(chart$x$series_names, "new")
})

test_that("theme functions", {
  chart <- chartgpu(ggplot2::economics[, c("date", "psavert")])
  expect_null(chartgpu_theme(chart)$x$options$theme)
  chart <- chartgpu_theme_dark(chart, palette = "#FFF")
  expect_identical(chart$x$options$theme, "dark")
  expect_identical(chart$x$options$palette, list("#FFF"))
  # palette kept if not provided
  expect_identical(chartgpu_theme_light(chart)$x$options$palette, list("#FFF"))
})

test_that("chartgpu_zoom()", {
  chart <- chartgpu(ggplot2::economics[, c("date", "psavert")]) |>
    chartgpu_zoom() |>
    chartgpu_zoom(type = "slider", start = 50)
  types <- vapply(chart$x$options$dataZoom, `[[`, character(1), "type")
  expect_identical(types, c("inside", "slider"))
  expect_identical(chart$x$options$dataZoom[[2]]$start, 50)
})

test_that("piegpu() and donutgpu()", {
  df <- data.frame(l = c("a", "b"), v = 1:2, col = c("#000", "#FFF"))
  serie <- piegpu(df)$x$options$series[[1]]
  expect_identical(serie$radius, list(0, "72%"))
  expect_identical(serie$data[[2]], list(name = "b", value = 2L, color = "#FFF"))

  serie <- donutgpu(df, aes(label = l, value = v * 10))$x$options$series[[1]]
  expect_identical(serie$data[[2]], list(name = "b", value = 20))
  expect_identical(serie$radius, list("40%", "72%"))
})

test_that("... is passed to chartgpu()", {
  chart <- scattergpu(cars, group = "g", sync_zoom = TRUE, animation = FALSE)
  expect_identical(chart$x$syncGroup, "g")
  expect_true(chart$x$syncZoom)
  expect_false(chart$x$options$animation)
})

test_that("JSON output", {
  chart <- chartgpu(data.frame(x = 1:3, y = c(1.5, NA, 3)))
  json <- as.character(htmlwidgets:::toJSON(chart))
  expect_match(json, "[[1,1.5],[2,null],[3,3]]", fixed = TRUE)
  json <- as.character(htmlwidgets:::toJSON(chartgpu()))
  expect_match(json, '"options":{}', fixed = TRUE)
})

test_that("chartgpu_axis_x() converts dates", {
  chart <- chartgpu(ggplot2::economics[, c("date", "psavert")]) |>
    chartgpu_axis_x(min = as.Date("2000-01-01"), max = as.POSIXct("2010-01-01", tz = "UTC"), name = "Date")
  expect_identical(chart$x$options$xAxis$min, as.numeric(as.Date("2000-01-01")) * 86400000)
  expect_identical(chart$x$options$xAxis$max, as.numeric(as.POSIXct("2010-01-01", tz = "UTC")) * 1000)
  expect_identical(chart$x$options$xAxis$name, "Date")
})

test_that("chartgpu_legend()", {
  data <- ggplot2::economics[, c("date", "psavert", "uempmed")]
  render <- function(chart) chart$preRenderHook(chart)

  chart <- chartgpu(data) |> chartgpu_legend(position = "bottom")
  expect_identical(chart$x$options$legend, list(show = TRUE, position = "bottom"))
  rendered <- render(chart)
  expect_equal(rendered$x$options$grid$bottom, 40 + 35)
  expect_null(rendered$x$legend_space)

  # space added to user margin, labels set after chartgpu_legend() are used
  chart <- chartgpu(data) |>
    chartgpu_options(grid = list(left = 80)) |>
    chartgpu_legend(position = "left") |>
    chartgpu_serie("psavert", label = "A longer label for psavert")
  expect_equal(render(chart)$x$options$grid$left, 80 + ceiling(36 + 6 * 26 + 8))

  # explicit space, no space, hidden legend
  expect_equal(render(chartgpu_legend(chartgpu(data), position = "top", space = 50))$x$options$grid$top, 90)
  expect_null(render(chartgpu_legend(chartgpu(data), position = "top", reserve_space = FALSE))$x$options$grid)
  hidden <- chartgpu_legend(chartgpu(data), show = FALSE)
  expect_false(hidden$x$options$legend$show)
  expect_null(render(hidden)$x$options$grid)

  # pie: slice names are used
  pie <- piegpu(data.frame(l = c("a", "a very long slice name"), v = 1:2)) |>
    chartgpu_legend(position = "right")
  expect_equal(render(pie)$x$options$grid$right, 20 + ceiling(36 + 6 * 22 + 8))

  expect_error(chartgpu_legend(chartgpu(data), position = "middle"))
})
