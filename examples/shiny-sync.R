
library(shiny)
library(rchartgpu)

ui <- fluidPage(
  fluidRow(
    column(
      width = 8,
      offset = 2,
      tags$h1("ChartGPU Sync in Shiny"),
      chartgpuOutput(outputId = "chart1", height = "350px"),
      chartgpuOutput(outputId = "chart2", height = "350px")
    )
  )
)

server <- function(input, output, session) {

  output$chart1 <- renderChartgpu({
    chartgpu(ggplot2::economics, aes(date, psavert), group = "grp") |>
      chartgpu_theme_light()
  })

  output$chart2 <- renderChartgpu({
    chartgpu(ggplot2::economics, aes(date, uempmed), group = "grp") |>
      chartgpu_theme_light()
  })

}

if (interactive())
  shinyApp(ui, server)
