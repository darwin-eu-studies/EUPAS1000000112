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

Attrition <- R6::R6Class(
  classname = "Attrition",
  inherit = DarwinShinyModules::ShinyModule,

  ## Active ----
  active = list(),
  ## Public ----
  public = list(
    initialize = function(files) {
      super$initialize()
      private$.attrition <- private$readAttrition(files)
    }
  ),
  ## Private ----
  private = list(
    ### Fields ----
    .attrition = NULL,

    ### Methods ----


    .UI = function() {
      shiny::tagList(
        shinyWidgets::pickerInput(
          inputId = shiny::NS(self$namespace, "database"),
          label = "Database",
          choices = unique(private$.attrition$database),
          multiple = TRUE,
          selected = unique(private$.attrition$database),
          options = list(`actions-box` = TRUE)
        ),
        shinyWidgets::pickerInput(
          inputId = shiny::NS(self$namespace, "cohort"),
          label = "Cohort",
          choices = unique(private$.attrition$cohort_name),
          multiple = TRUE,
          selected = unique(private$.attrition$cohort_name),
          options = list(`actions-box` = TRUE)
        ),
        DT::DTOutput(outputId = shiny::NS(self$namespace, "attrition"))
      )
    },

    .server = function(input, output, session) {
      output$attrition <- DT::renderDT({
        private$.attrition %>%
          dplyr::filter(
            .data$database %in% input$database,
            .data$cohort_name %in% input$cohort
          )
      })
    },

    readAttrition = function(files) {
      lapply(files, function(file) {
        if (dir.exists(file)) {
          cohortNames <- read.csv(file.path(file, "cohort-counts.csv"))[, c("cohort_definition_id", "cohort_name")]

          dbName <- strsplit(file, "/")[[1]][3]
          read.csv(file.path(file, "cohort-attrition.csv"))[, -1] %>%
            dplyr::inner_join(cohortNames, dplyr::join_by(cohort_definition_id == cohort_definition_id)) %>%
            dplyr::filter(.data$cohort_name == "stage_3b_4_2m_final") %>%
            dplyr::mutate(
              cohort_name = as.factor(.data$cohort_name),
              reason = as.factor(.data$reason)
            ) %>%
            dplyr::select(-"cohort_definition_id") %>%
            dplyr::mutate(database = dbName) %>%
            dplyr::relocate("cohort_name")
        }
      }) %>%
        dplyr::bind_rows()
    }
  )
)
