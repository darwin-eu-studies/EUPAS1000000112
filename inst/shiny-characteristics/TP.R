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

TP <- R6::R6Class(
  classname = "TP",
  inherit = DarwinShinyModules::ShinyModule,

  ## Active ----
  active = list(),

  ## Public ----
  public = list(
    initialize = function(files) {
      super$initialize()
      private$.pathways <- private$readPathways(files)
    }
  ),

  ## Private ----
  private = list(
    ### Fields ----
    .pathways = NULL,

    ### Methods ----
    .UI = function() {
      shiny::tagList(
        shiny::selectInput(
          inputId = shiny::NS(self$namespace, "age"),
          label = "Age Group",
          choices = unique(private$.pathways$age),
          selected = "all"
        ),
        shiny::selectInput(
          inputId = shiny::NS(self$namespace, "sex"),
          label = "Sex",
          choices = unique(private$.pathways$sex),
          selected = "all"
        ),
        shiny::selectInput(
          inputId = shiny::NS(self$namespace, "indexYear"),
          label = "Index Year",
          choices = unique(private$.pathways$indexYear),
          selected = "all"
        ),
        shiny::selectInput(
          inputId = shiny::NS(self$namespace, "targetCohort"),
          label = "Target Cohort",
          choices = unique(private$.pathways$targetCohort)
        ),
        shinyWidgets::pickerInput(
          inputId = shiny::NS(self$namespace, "database"),
          label = "Database",
          choices = unique(private$.pathways$database),
          multiple = TRUE,
          selected = unique(private$.pathways$database),
          options = list(`actions-box` = TRUE)
        ),
        DT::dataTableOutput(outputId = shiny::NS(self$namespace, "table")),
        shiny::p(shiny::markdown("_* People exist only in one pathway (row)_"))
      )
    },

    .server = function(input, output, session) {
      output$table <- DT::renderDataTable({
        private$.pathways %>%
          filter(
            .data$age == input$age,
            .data$sex == input$sex,
            .data$indexYear == input$indexYear,
            .data$targetCohort == input$targetCohort,
            .data$database %in% input$database
          ) %>%
          dplyr::arrange(desc(.data$freq))
      })
    },

    makeCombinations = function(treatmentPathways) {
      paths <- strsplit(x = treatmentPathways$path, split = "[\\+-]")

      treatmentPathways$path <- lapply(paths, function(path) {
        uniqueTreatments <- unique(path)
        uniqueTreatments <- uniqueTreatments[order(uniqueTreatments)]
        paste(uniqueTreatments, collapse = "+")
      }) %>%
        unlist()

      treatmentPathways %>%
        dplyr::group_by(.data$path, .data$age, .data$sex, .data$indexYear, .data$database, .data$targetCohort) %>%
        dplyr::summarise(freq = sum(.data$freq), .groups = "drop") %>%
        dplyr::ungroup() %>%
        dplyr::relocate("path", "freq") %>%
        dplyr::mutate(
          age = as.factor(.data$age),
          sex = as.factor(.data$sex),
          indexYear = as.factor(.data$indexYear),
          database = as.factor(.data$database),
          targetCohort = as.factor(.data$targetCohort)
        )
    },

    readPathways = function(files) {
      lapply(files, function(file) {
        if (file.exists(file)) {
          dbName <- strsplit(file, "/")[[1]][3]
          targetCohort <- strsplit(file, "/")[[1]][5]
          read.csv(file) %>%
            dplyr::mutate(
              database = dbName,
              targetCohort = targetCohort
            ) %>%
            private$makeCombinations()
        }
      }) %>%
        dplyr::bind_rows()
    }
  )
)
