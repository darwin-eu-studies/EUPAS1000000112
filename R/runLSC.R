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

#' runLSC
#'
#' @param cdm (`cdm_reference`)
#' @param outputDir (`character(1)`) Output directory
#' @param dbName (`character(1)`) Database name
#' @param dummy (`logical`: `FALSE`) `TRUE`: Patient level data will be written for testing. Files with have a `pl-` prefix. `FALSE`: No patient level data will be written.
#'
#' @return (`ResultSummary`)
#' @export
runLSC <- function(cdm, outputDir, dbName, TNMAdjustment = TRUE, dummy = FALSE) {
  message("Adjusting cohort table for LSC")

  outputDir <- if (TNMAdjustment) {
    normalizePath(file.path(outputDir, dbName, "LSC_TNM_adjusted"), mustWork = FALSE)
  } else {
    normalizePath(file.path(outputDir, dbName, "LSC"), mustWork = FALSE)
  }

  if (!dir.exists(outputDir)) dir.create(outputDir, recursive = TRUE)

  namesMap <- list(
    treatment_cohort_table = "all",
    immuno_cohort_table = "immunotherapy",
    chemo_cohort_table = "chemotherapy"
  )

  for (treatment_table in c("treatment_cohort_table", "immuno_cohort_table", "chemo_cohort_table")) {
    name <- namesMap[treatment_table]
    dir.create(file.path(outputDir, name), recursive = TRUE, showWarnings = FALSE)
    innerOutputDir <- file.path(outputDir, name)
    tryCatch({
      if (TNMAdjustment) {
        cdm <- createLSCCohortTable(
          cdm = cdm,
          cohortTableName = "nsclc_cohort_table",
          targetCohortTableName = "lsc_cohort_table",
          treatmentCohortTableName = treatment_table
        )
      } else {
        cdm$lsc_cohort_table <- cdm$nsclc_cohort_table %>%
          intersectTreatment(treatmentCohortTableName = treatment_table) %>%
          dplyr::compute(name = "lsc_cohort_table", temporary = FALSE, overwrite = TRUE) %>%
          omopgenerics::newCohortTable(.softValidation = TRUE)
      }

      cohortTableName <- "lsc_cohort_table"

      if (dummy) {
        cdm$lsc_cohort_table %>%
          write.csv(file.path(innerOutputDir, "pl-cohortTable.csv"))
      }

      sc <- cdm[[cohortTableName]] %>%
        CohortCharacteristics::summariseCharacteristics(
          demographics = TRUE,
          ageGroup = list(
            "18-64" = c(18, 64),
            "65-79" = c(65, 79),
            ">=80" = c(80, Inf)
          )
        )

      pdl1 <- cdm[["treatment_cohort_table"]] %>%
        measurementClassification()

      lsc <- cdm[[cohortTableName]] %>%
        PatientProfiles::addAge(
          ageGroup = list(
            "18-64" = c(18, 64),
            "65-79" = c(65, 79),
            ">=80" = c(80, Inf)
          )
        ) %>%
        PatientProfiles::addSex() %>%
        CohortCharacteristics::summariseLargeScaleCharacteristics(
          strata = list(
            "age_group",
            "sex"
          ),
          window = list(
            c(-Inf, -1),
            c(-365, -31),
            c(-30, -1),
            c(0, 0),
            c(1, 30),
            c(1, 90),
            c(1, 365)
          ),
          eventInWindow = c(
            "condition_occurrence",
            "drug_exposure"
          )
        )

      omopgenerics::exportSummarisedResult(
        lsc,
        minCellCount = 5,
        fileName = "lsc-result.csv",
        path = innerOutputDir
      )

      omopgenerics::exportSummarisedResult(
        sc,
        minCellCount = 5,
        fileName = "sc-result.csv",
        path = innerOutputDir
      )

      write.csv(
        x = pdl1,
        file = file.path(innerOutputDir, "PD-L1-classification.csv")
      )
    }, error = function(e) {
      writeLines(c(
        "LSC could not be executed with the following message",
        as.character(e)
      ), file.path(innerOutputDir, "errorLog.txt"))
    })
  }
}
