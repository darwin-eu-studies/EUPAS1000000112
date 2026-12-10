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

Survival <- R6::R6Class(
  classname = "Survival",
  inherit = ShinyModule,

  active = list(),
  public = list(
    initialize = function(paths) {
      super$initialize()
      private$.paths <- paths
      private$readFiles()
      private$makeTable()
    },

    UI = function() {
      shiny::tagList(
        plotly::plotlyOutput(outputId = shiny::NS(private$.namespace, "plot")),
        gt::gt_output(outputId = shiny::NS(private$.namespace, "table"))
      )
    },

    server = function(input, output, session) {
      shiny::moduleServer(id = self$moduleId, module = function(input, output, session) {
        output$plot <- plotly::renderPlotly({
          gg <- ggplot2::ggplot(private$.data) +
            ggplot2::geom_line(mapping = ggplot2::aes(x = time, y = estimate, colour = label)) +
            ggplot2::labs(x = "Time in years", y = "Survival probability") +
            ggplot2::theme_bw()
          plotly::ggplotly(gg)
        })

        output$table <- gt::render_gt({
          private$.table
        })
      })
    }
  ),

  private = list(
    .paths = "",
    .data = NULL,
    .table = NULL,

    readFiles = function() {
      files <- as.list(private$.paths)
      names(files) <- c("Chemotherapy", "Nivilumab+Ipilimumab", "Nivolumab", "Pembrolizumab")
      private$.data <- lapply(seq_len(length(files)), function(i) {
        res <- omopgenerics::importSummarisedResult(files[[i]]) |>
          private$makeAgeGroup()
        g <- CohortSurvival::plotSurvival(res, xscale = "years", facet = "strata_name", colour = "strata_level")
        g$data %>%
          mutate(label = names(files[i]))
      }) |>
        bind_rows()
    },

    makeTable = function() {
      private$.table <- lapply(private$.paths, omopgenerics::importSummarisedResult) |>
        omopgenerics::bind() |>
        CohortSurvival::tableSurvival(timeScale = "years", times = c(1, 2, 3))

      private$.table[["_data"]] <- private$.table[["_data"]] %>%
        dplyr::mutate(`Target cohort` = dplyr::case_when(
          .data[["Target cohort"]] == "exclusive_chemo_cohort" ~ "Chemotherapy",
          .data[["Target cohort"]] == "niv_ipi_combination_cohort" ~ "Nivilumab+Ipilimumab",
          .data[["Target cohort"]] == "nivo_cohort" ~ "Nivolumab",
          .data[["Target cohort"]] == "pembro_cohort" ~ "Pembrolizumab"
        ),
        `Outcome name` = "Death"
      )

      private$.table <- private$.table %>%
        gt::cols_label(
          gt::contains("1 years") ~ "1-year survival estimate",
          gt::contains("2 years") ~ "2-year survival estimate",
          gt::contains("3 years") ~ "3-year survival estimate"
        )
    },

    makeAgeGroup = function(data) {
      ageGroups <- data %>%
        filter(.data$strata_name == "age") %>%
        mutate(
          strata_name = "age_group",
          strata_level = case_when(
            .data$strata_level >= 18 & .data$strata_level <= 64 ~ "18-64",
            .data$strata_level >= 65 & .data$strata_level <= 79 ~ "65-79",
            .data$strata_level >= 80 ~ ">80"
          )
        ) %>%
        group_by(
          .data$result_id, .data$cdm_name, .data$group_name, .data$group_level,
          .data$strata_name, .data$strata_level, .data$variable_name, .data$variable_level,
          .data$estimate_type, .data$estimate_name, .data$additional_name, .data$additional_level
        ) %>%
        summarise(
          estimate_value = as.character(
            mean(as.numeric(.data$estimate_value), na.rm = TRUE)
          )
        ) %>%
        ungroup()

      dplyr::bind_rows(
        data %>%
          filter(.data$strata_name != "age"),
        ageGroups
      )
    }
  )
)
