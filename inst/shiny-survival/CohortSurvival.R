# Copyright 2026 European Medicines Agency
#
# This software is developed by the DARWIN EU Coordination Centre
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

# This study code contains unmodified open source dependencies.

CohortSurvival <- R6::R6Class(
  classname = "CohortSurvival",
  inherit = DarwinShinyModules::ShinyModule,

  public = list(
    initialize = function(data, summmarisedResults) {
      super$initialize()
      private$.data <- data
      private$.summmarisedResults <- summmarisedResults
    }
  ),

  private = list(
    .data = NULL,
    .summmarisedResults = NULL,

    .UI = function() {
      shiny::tagList(
        shiny::selectInput(
          inputId = shiny::NS(self$namespace, "age"),
          label = "Age Group",
          choices = unique(private$.data$age_group),
          selected = "overall",
          multiple = FALSE
        ),
        shiny::selectInput(
          inputId = shiny::NS(self$namespace, "pdl1"),
          label = "PDL-1",
          choices = unique(private$.data$pdl1),
          selected = "overall",
          multiple = FALSE
        ),
        shiny::selectInput(
          inputId = shiny::NS(self$namespace, "sex"),
          label = "Sex",
          choices = unique(private$.data$sex),
          selected = "overall",
          multiple = FALSE
        ),
        plotly::plotlyOutput(outputId = shiny::NS(self$namespace, "plot")),
        gt::gt_output(shiny::NS(self$namespace, "table"))
      )
    },

    .server = function(input, output, session) {
      output$plot <- plotly::renderPlotly({
        gg <- private$.data %>%
          dplyr::filter(
            .data$age_group == input$age,
            .data$sex == input$sex,
            .data$pdl1 == input$pdl1
          ) %>%
        ggplot(
          mapping = aes(
            x = time,
            y = estimate,
            colour = target_cohort,
            fill = target_cohort
          )) +
          geom_ribbon(
            mapping = aes(
              ymin = estimate_95CI_lower,
              ymax = estimate_95CI_upper,
              group = target_cohort,
              colour = NULL
            ),
            alpha = 0.2
          ) +
          geom_line(linewidth = 1) +
          labs(
            title = "Survival",
            subtitle = sprintf("Sex: %s\nAge: %s\nPDL-1: %s", input$sex, input$age, input$pdl1),
            x = "Time (years)"
          )
        gp <- plotly::ggplotly(gg)

        for (i in seq_along(gp$x$data)) {
          # Is the layer the first entry of the group?
          is_first <- grepl("^\\(.*?,1\\)", gp$x$data[[i]]$name)
          # Extract the group identifier and assign it to the name and legendgroup arguments
          gp$x$data[[i]]$name <- gsub("^\\((.*?),\\d+\\)", "\\1", gp$x$data[[i]]$name)
          gp$x$data[[i]]$legendgroup <- gp$x$data[[i]]$name
          # Show the legend only for the first layer of the group
          if (!is_first) gp$x$data[[i]]$showlegend <- FALSE
        }

        return(gp)
      })

      output$table <- gt::render_gt({
        CohortSurvival::tableSurvival(
          private$.summmarisedResults,
          times = c(1, 2, 3),
          timeScale = "years"
        )
      })
    }
  )
)
