# rchartgpu 0.1.0

* New function `chartgpu_legend()` to set the position of the legend and reserve space for it around the plot area.
* New vignettes: "Get started with rchartgpu" and "Line charts and time series".
* `chartgpu_axis_x()`: `min` and `max` accept `Date` and `POSIXct` values.
* Updated ChartGPU JavaScript library to 0.4.0 (https://github.com/ChartGPU/ChartGPU/releases/tag/v0.4.0)
* `chartgpu_serie()` now works on charts created with a `mapping`, and `data` replaces existing series data.
* `chartgpu_options()` can now replace unnamed options such as `series` or `dataZoom`.
* Time axis is detected from the variable mapped on `x` (`Date` and `POSIXct`/`POSIXlt`).
* `data.table` objects are now supported, mapping on expressions too (e.g. `aes(date, value * 100)`).
* `piegpu()` / `donutgpu()` accept an `aes()` mapping, default `radius` is now a list (`list(0, "72%")`).
* `scattergpu()`, `bargpu()`, `piegpu()` and `donutgpu()` pass `...` to `chartgpu()`.
* An error message is displayed in the widget if WebGPU is not available.
* Fix duplicated listeners when connecting several charts with `group`.
* JavaScript is bundled in a single file so that self-contained HTML works with all ChartGPU features.
