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

Counts <- R6::R6Class(
  classname = "Counts",
  inherit = DarwinShinyModules::ShinyModule,
  active = list(),

  ## Public ----
  public = list(
    initialize = function(files) {
      super$initialize()
      private$.counts <- private$readCounts(files)
    }
  ),

  ## Private ----
  private = list(
    ### Fields ----
    .counts = NULL,

    ### Methods ----
    .UI = function() {
      shiny::tagList(
        shinyWidgets::pickerInput(
          inputId = shiny::NS(self$namespace, "database"),
          label = "Database",
          choices = unique(private$.counts$database),
          multiple = TRUE,
          selected = unique(private$.counts$database)[1],
          options = list(`actions-box` = TRUE)
        ),
        DT::DTOutput(outputId = shiny::NS(self$namespace, "cohortCounts"))
      )
    },

    .server = function(input, output, session) {
      output$cohortCounts <- DT::renderDT({
        private$.counts %>%
          dplyr::filter(
            .data$database %in% input$database,
            .data$cohort_name %in% c("stage_3b_4_2m_final", "stage_3b_4_2m_who_ps_0", "stage_3b_4_2m_who_ps_1", "stage_3b_4_2m_who_ps_2", "stage_3b_4_2m_who_ps_3")
          ) %>%
          dplyr::select(-"number_records", -"cohort_name_snakecase")
      })
    },

    readCounts = function(files) {
      lapply(files, function(file) {
        if (file.exists(file)) {
          dbName <- strsplit(file, "/")[[1]][3]
          read.csv(file)[, -1] %>%
            dplyr::mutate(database = dbName)
        }
      }) %>%
        dplyr::bind_rows() %>%
        dplyr::select(-"cohort_definition_id")
    }
  )
)
