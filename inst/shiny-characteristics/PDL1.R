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

PDL1 <- R6::R6Class(
  classname = "PDL1",
  inherit = DarwinShinyModules::ShinyModule,

  active = list(
    pdl1 = function() return(private$.pdl1)
  ),
  public = list(
    initialize = function(files) {
      super$initialize()
      private$.pdl1 <- private$readPDL1Files(files)
    }
  ),
  private = list(
    .pdl1 = NULL,

    .UI = function() {
      shiny::tagList(
        shinyWidgets::pickerInput(
          inputId = shiny::NS(self$namespace, "database"),
          label = "Database",
          choices = unique(private$.pdl1$database),
          multiple = TRUE,
          selected = unique(private$.pdl1$database),
          options = list(`actions-box` = TRUE)
        ),
        shinyWidgets::pickerInput(
          inputId = shiny::NS(self$namespace, "treatment_class"),
          label = "Treatment Class",
          choices = unique(private$.pdl1$treatment_class),
          multiple = TRUE,
          selected = unique(private$.pdl1$treatment_class),
          options = list(`actions-box` = TRUE)
        ),
        shinyWidgets::pickerInput(
          inputId = shiny::NS(self$namespace, "group"),
          label = "Group",
          choices = unique(private$.pdl1$group),
          multiple = TRUE,
          selected = unique(private$.pdl1$group),
          options = list(`actions-box` = TRUE)
        ),
        shinyWidgets::pickerInput(
          inputId = shiny::NS(self$namespace, "drug"),
          label = "Drug",
          choices = unique(private$.pdl1$drug),
          multiple = TRUE,
          selected = unique(private$.pdl1$drug),
          options = list(`actions-box` = TRUE)
        ),
        DT::DTOutput(outputId = shiny::NS(self$namespace, "pdl1"))
      )
    },

    .server = function(input, output, session) {
      output$pdl1 <- DT::renderDT({
        private$.pdl1 %>%
          dplyr::filter(
            .data$database %in% input$database,
            .data$treatment_class %in% input$treatment_class,
            .data$group %in% input$group,
            .data$drug %in% input$drug
          )
      })
    },

    readPDL1Files = function(files) {
      lapply(files, function(file) {
        type <- stringr::str_extract(pattern = "(chemotherapy|immunotherapy|all)", file)
        read.csv(file)[-1] %>%
          dplyr::mutate(treatment_class = type)
      }) %>%
        dplyr::bind_rows() %>%
        dplyr::filter(!is.na(.data$group)) %>%
        dplyr::mutate(database = "NCR") %>%
        dplyr::rename(drug = "cohort_name")
    }
  )
)

pdl1 <- PDL1$new(files = c(
  "./data/NCR/LSC_TNM_adjusted/all/PD-L1-classification.csv",
  "./data/NCR/LSC_TNM_adjusted/chemotherapy/PD-L1-classification.csv",
  "./data/NCR/LSC_TNM_adjusted/immunotherapy/PD-L1-classification.csv"
))


shiny::shinyApp(ui = pdl1$UI, server = pdl1$server)
