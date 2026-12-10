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

#' runSurvival
#'
#' Performs survival analysis
#'
#' @param cdm (`cdm_reference`) CDM reference
#' @param cohortSet (`data.frame`) Cohort set
#' @param outputDir (`character(1)`) Output directory to write output files to.
#' @param nsclcCohort (`character(1)`) NSCLC cohort name.
#'
#' @return (`NULL`)
#' @export
runSurvival <- function(cdm, cohortSet, outputDir, dbName, nsclcCohort) {
  survivalOutputPath <- file.path(outputDir, dbName, "survival", nsclcCohort)
  dir.create(survivalOutputPath, recursive = TRUE, showWarnings = FALSE)
  cdm <- makeSurvivalCohorts(
    cdm = cdm,
    cohortSet = cohortSet,
    nsclcCohort = nsclcCohort
  )

  cohorts <- c(
    "pembro_cohort",
    "nivo_cohort",
    "niv_ipi_combination_cohort",
    "exclusive_chemo_cohort"
  )

  cdm <- generateDeathCohortSet(
    cdm = cdm,
    name = "nsclc_death"
  )

  for (cohort in cohorts) {
    nRows <- cdm[[cohort]] %>%
      head() %>%
      dplyr::collect() %>%
      nrow()

    if (nRows > 0) {
      deathRows <- cdm$nsclc_death %>%
        head() %>%
        dplyr::collect() %>%
        nrow()

      if (deathRows > 0) {
        survEstimate <- CohortSurvival::estimateSingleEventSurvival(
          cdm = cdm,
          targetCohortTable = cohort,
          outcomeCohortTable = "nsclc_death",
          strata = list(
            c("age_group"),
            c("sex"),
            c("pdl1")
          ),
          restrictedMeanFollowUp = 365.25*4
        )

        omopgenerics::exportSummarisedResult(
          survEstimate,
          minCellCount = 5,
          fileName = sprintf("%s.csv", cohort),
          path = survivalOutputPath
        )
      } else {
        omopgenerics::exportSummarisedResult(
          omopgenerics::emptySummarisedResult(),
          minCellCount = 5,
          fileName = sprintf("%s.csv", cohort),
          path = survivalOutputPath
        )
      }
    } else {
      omopgenerics::exportSummarisedResult(
        omopgenerics::emptySummarisedResult(),
        minCellCount = 5,
        fileName = sprintf("%s.csv", cohort),
        path = survivalOutputPath
      )
    }
  }
  return(invisible(NULL))
}

#' ZipSurvivalResults
#'
#' @param outputDir (`character(1)`) Path to output folder.
#' @param dbName (`character(1)`) Name of database
#'
#' @returns `NULL`
#' @export
zipSurvivalResults <- function(outputDir, dbName) {
  zipPath <- file.path(outputDir, sprintf("P2-C3-003-%s-Survival.zip", dbName))
  utils::zip(
    zipfile = zipPath,
    files = list.files(file.path(outputDir, dbName, "survival"), full.names = TRUE),
    flags = "-j"
  )
  message(sprintf("Zipped files to: %s", zipPath))
}
