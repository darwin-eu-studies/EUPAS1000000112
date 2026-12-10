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

#' generateCohorts
#'
#' @param cdm (`cdm_reference`) CDM Reference from `CDMConnector`
#' @param cohortTableName (`character(1)`) Name of the cohort table.
#'
#' @return (`cdm_reference`)
#' @export
generateCohorts <- function(cdm, cohortTableName, outputDir, dbName) {
  dir.create(outputDir, recursive = TRUE, showWarnings = FALSE)
  assertions <- checkmate::makeAssertCollection()
  checkmate::assertClass(cdm, classes = "cdm_reference", add = assertions)
  checkmate::assertCharacter(cohortTableName, len = 1, add = assertions)
  checkmate::reportAssertions(assertions)

  outputDir <- file.path(outputDir, dbName)
  if (!dir.exists(outputDir)) dir.create(outputDir, recursive = TRUE)

  path <- system.file(package = "EUPAS1000000112", "cohorts")
  cohortSet <- CDMConnector::readCohortSet(path)
  cdm <- CDMConnector::generateCohortSet(
    cdm = cdm,
    cohortSet = cohortSet,
    name = cohortTableName
  )

  ids <- cohortSet %>%
    dplyr::filter(startsWith(.data$cohort_name, "stage")) %>%
    dplyr::pull(.data$cohort_definition_id)

  cdm$treatment_cohort_table <- cdm[[cohortTableName]] %>%
    dplyr::filter(!.data$cohort_definition_id %in% ids) %>%
    dplyr::compute(name = "treatment_cohort_table", temporary = FALSE, overwrite = TRUE)

  cdm$nsclc_cohort_table <- cdm[[cohortTableName]] %>%
    dplyr::filter(.data$cohort_definition_id %in% ids) %>%
    dplyr::compute(name = "nsclc_cohort_table", temporary = FALSE, overwrite = TRUE)

  # stage 3b 4
  nsclc_3b_4_id <- cohortSet %>%
    dplyr::filter(.data$cohort_name == "stage_3b_4_2m_final") %>%
    dplyr::pull(.data$cohort_definition_id)

  cdm$nsclc_3b_4 <- cdm[[cohortTableName]] %>%
    dplyr::filter(.data$cohort_definition_id == nsclc_3b_4_id) %>%
    dplyr::compute(name = "nsclc_3b_4", temporary = FALSE, overwrite = TRUE)

  # stage 3b
  nsclc_3b_id <- cohortSet %>%
    dplyr::filter(.data$cohort_name == "stage_3b_2m_final") %>%
    dplyr::pull(.data$cohort_definition_id)

  cdm$nsclc_3b <- cdm[[cohortTableName]] %>%
    dplyr::filter(.data$cohort_definition_id == nsclc_3b_id) %>%
    dplyr::compute(name = "nsclc_3b", temporary = FALSE, overwrite = TRUE)

  # stage 4
  nsclc_4_id <- cohortSet %>%
    dplyr::filter(.data$cohort_name == "stage_4_2m_final") %>%
    dplyr::pull(.data$cohort_definition_id)

  cdm$nsclc_4 <- cdm[[cohortTableName]] %>%
    dplyr::filter(.data$cohort_definition_id == nsclc_4_id) %>%
    dplyr::compute(name = "nsclc_4", temporary = FALSE, overwrite = TRUE)

  cdm[[cohortTableName]] %>%
    CDMConnector::attrition() %>%
    dplyr::collect() %>%
    write.csv(file.path(outputDir, "cohort-attrition.csv"))

  cdm[[cohortTableName]] %>%
    CDMConnector::cohortCount() %>%
    dplyr::collect() %>%
    dplyr::inner_join(cohortSet, join_by(cohort_definition_id == cohort_definition_id)) %>%
    dplyr::select(-"cohort", -"json") %>%
    write.csv(file.path(outputDir, "cohort-counts.csv"))

  chemoIds <- cohortSet %>%
    dplyr::filter(.data$cohort_name %in% c(
      "vinorelbine", "pemetrexed", "paclitaxel", "gemcitabine", "docetaxel", "cisplatin", "carboplatin")
    ) %>%
    pull(.data$cohort_definition_id)

  immunoIds <- cohortSet %>%
    dplyr::filter(.data$cohort_name %in% c(
      "pembrolizumab", "nivolumab", "ipilimumab", "durvalumab", "cemiplimab", "atezolizumab")
    ) %>%
    pull(.data$cohort_definition_id)

  cdm[["chemo_cohort_table"]] <- cdm$treatment_cohort_table %>%
    dplyr::filter(.data$cohort_definition_id %in% chemoIds) %>%
    dplyr::compute(name = "chemo_cohort_table", temporary = FALSE)

  cdm[["immuno_cohort_table"]] <- cdm$treatment_cohort_table %>%
    dplyr::filter(.data$cohort_definition_id %in% immunoIds) %>%
    dplyr::compute(name = "immuno_cohort_table", temporary = FALSE)

  return(list(
    cdm = cdm,
    cohortSet = cohortSet
  ))
}
