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

LSC <- R6::R6Class(
  classname = "LSC",
  inherit = DarwinShinyModules::ShinyModule,
  active = list(),
  public = list(
    initialize = function(files) {
      super$initialize()
      private$.lscData <- private$readFiles(files)
      private$.lscDataTidy <- private$readFilesTidy(files)
    }
  ),
  ## Private ----
  private = list(
    ### Fields ----
    .lscData = NULL,
    .lscDataTidy = NULL,

    ### Methods ----
    .UI = function() {
      shiny::tagList(
        shinydashboard::tabItem(
          tabName = "lscTable",
          shiny::tabsetPanel(
            shiny::tabPanel(
              title = "Tidy",
              gt::gt_output(outputId = shiny::NS(private$.namespace, "lscTidy"))
            ),
            shiny::tabPanel(
              title = "Raw Conditions",
              DT::DTOutput(outputId = shiny::NS(private$.namespace, "lscTable_1")),
            ),
            shiny::tabPanel(
              title = "Raw Medicines",
              DT::DTOutput(outputId = shiny::NS(private$.namespace, "lscTable_2"))
            )
          )
        )
      )
    },

    .server = function(input, output, session) {
      getData <- shiny::reactive({
        counts <- private$.lscData %>%
          dplyr::filter(.data$estimate_name == "count")

        pct <- private$.lscData %>%
          dplyr::filter(.data$estimate_name == "percentage")

        df <- counts %>%
          dplyr::inner_join(
            pct,
            by = dplyr::join_by(
              cdm_name == cdm_name,
              result_id == result_id,
              group_name == group_name,
              group_level == group_level,
              strata_name == strata_name,
              strata_level == strata_level,
              variable_name == variable_name,
              variable_level == variable_level,
              additional_name == additional_name,
              additional_level == additional_level
            ), suffix = c("_count", "_pct")
          ) %>%
          dplyr::rename(
            `percentage (%)` = "estimate_value_pct",
            count = "estimate_value_count"
          ) %>%
          dplyr::select(-"estimate_type_pct", -"estimate_type_count", -"estimate_name_pct", -"estimate_name_count", -"additional_name") %>%
          dplyr::mutate(
            count = as.numeric(.data$count),
            `percentage (%)` = as.numeric(.data$`percentage (%)`)
          ) %>%
          dplyr::filter(.data$variable_name != "settings")
      })

      output$lscTable_1 <- DT::renderDT({
        getData() %>%
          dplyr::filter(
            .data$result_id == 1
          )
      }, options = list(scrollX = TRUE), filter = "top")

      output$lscTable_2 <- DT::renderDT({
        getData() %>%
          dplyr::filter(
            .data$result_id == 2,
            variable_level != "-inf to -1"
          )
      }, options = list(scrollX = TRUE), filter = "top")

      output$lscTidy <- gt::render_gt({
        conceptIds <- private$.lscDataTidy %>%
          dplyr::group_by(.data$cdm_name, .data$additional_level) %>%
          dplyr::filter(
            .data$estimate_type == "integer",
            .data$estimate_name == "count",
            .data$strata_level == "overall",
            .data$variable_level == "0 to 0"
          ) %>%
          dplyr::summarise(n = sum(as.numeric(.data$estimate_value), na.rm = TRUE), .groups = "drop") %>%
          dplyr::arrange(desc(.data$n)) %>%
          head(25) %>%
          dplyr::pull(.data$additional_level)

        private$.lscDataTidy %>%
          dplyr::filter(
            .data$additional_level %in% conceptIds,
            case_when(
              .data$result_id == 2 ~ variable_level != "-inf to -1",
              .default = TRUE
            )
          ) %>%
          CohortCharacteristics::tableLargeScaleCharacteristics()
      })
    },

    readFiles = function(files) {
      lapply(files, function(file) {
        if (file.exists(file)) {
          read.csv(file)
        }
      }) %>%
        dplyr::bind_rows() %>%
        dplyr::mutate(
          cdm_name = as.factor(.data$cdm_name),
          group_level = as.factor(.data$group_level),
          strata_name = as.factor(.data$strata_name),
          strata_level = as.factor(.data$strata_level),
          variable_level = as.factor(.data$variable_level),
          estimate_name = as.factor(.data$estimate_name),
          estimate_type = as.factor(.data$estimate_type)
        )
    },

    readFilesTidy = function(files) {
      lapply(files, function(file) {
        if (file.exists(file)) {
          dbName <- strsplit(file, "/")[[1]][3]
          x <- omopgenerics::importSummarisedResult(file)
        }
      }) %>%
        dplyr::bind_rows()
    }
  )
)
