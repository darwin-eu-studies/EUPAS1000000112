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

Abstract <- R6::R6Class(
  classname = "Abstract",
  inherit = DarwinShinyModules::ShinyModule,

  ## Active ----
  active = list(),

  ## Public ----
  public = list(
    initialize = function() {
      super$initialize()
      private$.title <- shiny::markdown(readLines("./md/title.md"))
      private$.rationale <- shiny::markdown(readLines("./md/rationale.md"))
      private$.question <- shiny::markdown(readLines("./md/question.md"))
      private$.methods <- shiny::markdown(readLines("./md/methods.md"))
    }
  ),

  ## Private ----
  private = list(
    .id = "P2-C3-003",
    .title = "",
    .rationale = "",
    .question = "",
    .methods = "",

    .UI = function() {
      shiny::tagList(
        shiny::h1(private$.title),
        shiny::tabsetPanel(
          shiny::tabPanel(
            title = "Rationale and Background",
            private$.rationale
          ),
          shiny::tabPanel(
            title = "Research question and objectives",
            private$.question
          ),
          shiny::tabPanel(
            title = "Research Methods",
            private$.methods
          )
        )
      )
    }
  )
)
