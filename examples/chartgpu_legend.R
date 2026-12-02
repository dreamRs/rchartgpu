data <- ggplot2::economics[, c("date", "psavert", "uempmed")]

# Legend below the chart
chartgpu(data) |>
  chartgpu_legend(position = "bottom")

# Legend on the left, with custom labels
chartgpu(data) |>
  chartgpu_serie("psavert", label = "Personal savings rate") |>
  chartgpu_serie("uempmed", label = "Median duration of unemployment") |>
  chartgpu_legend(position = "left")

# Legend drawn over the chart
chartgpu(data) |>
  chartgpu_legend(position = "top", reserve_space = FALSE)

# Hide legend
chartgpu(data) |>
  chartgpu_legend(show = FALSE)
