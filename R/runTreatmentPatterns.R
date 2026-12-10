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

getEventCohorts <- function(cohortSet) {
  cohortSet %>%
    dplyr::filter(!startsWith(.data$cohort_name, "stage_")) %>%
    dplyr::select("cohort_definition_id", "cohort_name") %>%
    dplyr::rename(cohortId = "cohort_definition_id", cohortName = "cohort_name") %>%
    dplyr::mutate(type = "event")
}

getTargetCohorts <- function(events, cohortSet) {
  cohortSet %>%
    dplyr::filter(!.data$cohort_definition_id %in% events$cohortId) %>%
    dplyr::select("cohort_definition_id", "cohort_name") %>%
    dplyr::rename(cohortId = "cohort_definition_id", cohortName = "cohort_name") %>%
    dplyr::mutate(type = "target")
}

#' runTreatmentPatterns
#'
#' @param cdm (`cdm_reference`) CDM Reference from `CDMConnector`
#' @param cohortSet (`CohortSet`) Cohort set created by `generateCohorts()`
#' @param outputDir (`character(1)`) Output directory
#' @param dbName (`character(1)`) Database name
#' @param firstTreatmentWindow (`numeric`: `42`) Integerish number representing the window in days from first treatment.
#' @param dummy (`logical`: `FALSE`) `TRUE`: Patient level data will be written for testing. Files with have a `pl-` prefix. `FALSE`: No patient level data will be written.
#' @param cohortTableName (`character(1)`: `""`) Name of the cohort table, only used if `TNMAdjustment = FALSE`
#' @param TNMAdjustment (`logical(1)`: `FALSE`) `TRUE`: Do TNM adjustment, ignore `cohortTableName`; `FALSE`: Do not do TNM adjustment, use `cohortTableName`
#'
#' @return `invisible(NULL)`
#' @export
runTreatmentPatterns <- function(cdm, cohortSet, outputDir, dbName, cohortTableName = "", TNMAdjustment = TRUE, firstTreatmentWindow = 42, dummy = FALSE) {
  assertions <- checkmate::makeAssertCollection()
  checkmate::assertClass(cdm, classes = "cdm_reference", add = assertions)
  checkmate::assertClass(cohortSet, classes = "CohortSet", add = assertions)
  checkmate::assertCharacter(outputDir, len = 1, add = assertions)
  checkmate::assertCharacter(dbName, len = 1, add = assertions)
  checkmate::assertIntegerish(firstTreatmentWindow, len = 1, lower = 1, upper = 365, add = assertions)
  checkmate::assertCharacter(cohortTableName, len = 1, add = assertions)
  checkmate::assertLogical(TNMAdjustment, len = 1, add = assertions)
  checkmate::reportAssertions(assertions)

  events <- getEventCohorts(cohortSet)
  targets <- getTargetCohorts(events, cohortSet)

  chemoEvents <- events %>%
    filter(.data$cohortName %in% c("vinorelbine", "pemetrexed", "paclitaxel", "gemcitabine", "docetaxel", "cisplatin"))

  immunoEvents <- events %>%
    filter(.data$cohortName %in% c("pembrolizumab", "nivolumab", "ipilimumab", "durvalumab", "cemiplimab", "atezolizumab", "carboplatin"))

  tpOutputDir <- outputDir

  for (name in targets$cohortName) {
    message(sprintf("> Starting on cohort: %s", name))

    targetEventTables <- list(
      targetEventsAll = targets %>%
        dplyr::filter(.data$cohortName == name) %>%
        dplyr::bind_rows(events),

      targetEventsChemoTable = targets %>%
        dplyr::filter(.data$cohortName == name) %>%
        dplyr::bind_rows(chemoEvents),

      targetEventsImmunoTable = targets %>%
        dplyr::filter(.data$cohortName == name) %>%
        dplyr::bind_rows(immunoEvents)
    )

    outputDir <- if (TNMAdjustment) {
      normalizePath(file.path(tpOutputDir, dbName, "TP_TNM_adjusted", name), mustWork = FALSE)
    } else {
      normalizePath(file.path(tpOutputDir, dbName, "TP", name), mustWork = FALSE)
    }

    if (!dir.exists(outputDir)) dir.create(outputDir, recursive = TRUE)
      if (TNMAdjustment) {
        cdm <- createLSCCohortTable(
          cdm = cdm,
          cohortTableName = "nsclc_cohort_table",
          targetCohortTableName = "tp_cohort_table",
          treatmentCohortTableName = "treatment_cohort_table"
        )

        cdm$tp_cohort_table <- cdm$tp_cohort_table %>%
          dplyr::union_all(cdm$treatment_cohort_table) %>%
          dplyr::compute()
      } else {
        cdm$tp_cohort_table <- cdm$nsclc_cohort_table %>%
          intersectTreatment(treatmentCohortTableName = "treatment_cohort_table") %>%
          dplyr::union_all(cdm$treatment_cohort_table) %>%
          dplyr::compute()
      }

      cohortTableName <- "tp_cohort_table"

      for (i in seq_len(length(targetEventTables))) {
        label <- names(targetEventTables[i])
        message(sprintf(">> starting on %s", label))
        innerOutputDir <- file.path(outputDir, label)
        dir.create(innerOutputDir, recursive = TRUE, showWarnings = FALSE)
        tryCatch({
          outputEnv <- TreatmentPatterns::computePathways(
            cohorts = targetEventTables[[i]],
            cohortTableName = cohortTableName,
            cdm = cdm,
            minEraDuration = 0,
            combinationWindow = 1,
            minPostCombinationDuration = 0,
            eraCollapseSize = firstTreatmentWindow
          )

          on.exit(Andromeda::close(outputEnv))

          outputEnv$treatmentHistory <- outputEnv$treatmentHistory %>%
            dplyr::group_by(.data$personId) %>%
            dplyr::filter(.data$eventStartDate <= min(.data$eventStartDate) + firstTreatmentWindow)

          outputEnv$treatmentHistory %>%
            dplyr::group_by(.data$eventCohortName) %>%
            dplyr::summarise(n = dplyr::n()) %>%
            dplyr::mutate(n = dplyr::case_when(
              .data$n < 5 ~ 5,
              .default = .data$n
            )) %>%
            dplyr::collect() %>%
            write.csv(file.path(innerOutputDir, "treatmentCounts.csv"))

          outputEnv$treatmentHistory %>%
            dplyr::collect() %>%
            dplyr::group_by(.data$eventCohortName) %>%
            dplyr::summarise(
              minimum = min(.data$durationEra, na.rm = TRUE),
              Q25 = stats::quantile(.data$durationEra, 0.25, na.rm = TRUE),
              med = stats::median(.data$durationEra, na.rm = TRUE),
              Q75 = stats::quantile(.data$durationEra, 0.75, na.rm = TRUE),
              maximum = max(.data$durationEra, na.rm = TRUE)
            ) %>%
            write.csv(file.path(innerOutputDir, "treatmentDurations.csv"))

          TreatmentPatterns::export(
            andromeda = outputEnv,
            outputPath = innerOutputDir,
            # >=0 & <18; >=18 & <65; >=65 & <80; >=80 & <150
            ageWindow = c(0, 17, 65, 80, 150),
            minCellCount = 5,
            censorType = "minCellCount"
          )
        }, error = function(e) {
          writeLines(c(
            sprintf("%s could not be executed with the following message: ", name),
            as.character(e)
          ), file.path(innerOutputDir, "errorLog.txt"))
        })
      }

      if (dummy) {
        cdm$tp_cohort_table %>%
          dplyr::collect() %>%
          write.csv(file = file.path(outputDir, "pl-cohortTable.csv"))

        outputEnv$treatmentHistory %>%
          dplyr::collect() %>%
          write.csv(file = file.path(outputDir, "pl-treatmentHistory.csv"))
      }
  }
  return(invisible(NULL))
}
