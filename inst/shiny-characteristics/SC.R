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

SC <- R6::R6Class(
  classname = "SC",
  inherit = DarwinShinyModules::ShinyModule,

  ## Active ----
  active = list(),

  ## Public ----
  public = list(
    initialize = function(files) {
      super$initialize()
      private$.scData <- private$readData(files)
      private$.scDataTidy <- private$readDataTidy(files)
    }
  ),

  ## Private ----
  private = list(
    ### Fields ----
    .scData = NULL,
    .scDataTidy = NULL,

    ### Methods ----
    .UI = function() {
      shiny::tagList(
        shiny::h2("Characterisation"),
        shiny::tabsetPanel(
          shiny::tabPanel(
            title = "Tidy",
            gt::gt_output(outputId = shiny::NS(self$namespace, "scTidy"))
          ),
          shiny::tabPanel(
            title = "Raw",
            DT::DTOutput(outputId = shiny::NS(self$namespace, "scTable"))
          )
        )
      )
    },

    .server = function(input, output, session) {
      output$scTable <- DT::renderDT({
        private$.scData
      }, options = list(scrollX = TRUE), filter = "top")

      output$scTidy <- gt::render_gt({
        CohortCharacteristics::tableCharacteristics(private$.scDataTidy)
      })
    },

    readDataTidy = function(files) {
      lapply(files, function(file) {
        if (file.exists(file)) {
          dbName <- strsplit(file, "/")[[1]][3]
          omopgenerics::importSummarisedResult(file)
        }
      }) %>%
        dplyr::bind_rows()
    },

    readData = function(files) {
      lapply(files, function(file) {
        if (file.exists(file)) {
          dbName <- strsplit(file, "/")[[1]][3]
          read.csv(file)[, -1] %>%
            dplyr::mutate(database = dbName)
        }
      }) %>%
        dplyr::bind_rows() %>%
        relocate("database")
    }
  )
)

