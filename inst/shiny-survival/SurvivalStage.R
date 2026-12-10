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

SurvivalStage <- R6::R6Class(
  classname = "SurvivalStage",
  inherit = DarwinShinyModules::ShinyModule,
  public = list(
    initialize = function(path) {
      super$initialize()
      files <- list.files(path, full.names = TRUE)
      modNames <- sapply(files, function(file) {
        p <- strsplit(file, split = "/") |>
          unlist()
        len <- length(p)
        label <- p[len] |>
          strsplit("\\.") |>
          unlist()
        label[1]
      })
      private$.survModules <- lapply(files, function(file) {
        data <- omopgenerics::importSummarisedResult(file)
        mod <- CohortSurvival$new(data)
        mod$parentNamespace <- self$namespace
        return(mod)
      })
      names(private$.survModules) <- modNames
      return(invisible(self))
    }
  ),

  private = list(
    .survModules = list(),

    .UI = function() {
      l <- lapply(seq_len(length(private$.survModules)), function(i) {
        module <- private$.survModules[[i]]
        module$UI()
        label <- names(private$.survModules)[i]
        shiny::tabPanel(title = label, module$UI())
      })

      shiny::tagList(
        do.call(shiny::tabsetPanel, args = l)
      )
    },

    .server = function(input, output, session) {
      for (module in private$.survModules) {
        module$server(input, output, session)
      }
    }
  )
)
