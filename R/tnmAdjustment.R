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

readTNMLookUp <- function() {
  x <- read.csv(system.file(package = "EUPAS1000000112", "TNM_concepts/TNM-all.csv"))

  x$tnm_type <- stringr::str_extract_all(
    string = x$Code,
    pattern = "(T0|T1|T2|T3|T4|Ta|Ti|TX|N0|N1|N2|N3|N4|NX|M0|M1|MX|Stage-\\d[\\w]?)",
    simplify = TRUE
  )
  x$tnm_type <- as.character(x$tnm_type)

  tnmConceptIds <- x[c("Id", "Code", "tnm_type")]
  names(tnmConceptIds) <- c("tnm_concept_id", "code", "tnm_type")

  tnmConceptIds <- tnmConceptIds[!is.na(tnmConceptIds$tnm_type), ]
  return(tnmConceptIds)
}

insertTNMLookUp <- function(cdm, tableName = "tnm_look_up") {
  tnmLookUpTable <- readTNMLookUp()

  cdm <- CDMConnector::insertTable(
    cdm = cdm,
    name = tableName,
    table = tnmLookUpTable
  )
  return(cdm)
}

addTNM <- function(table) {
  cdm <- attr(table, "cdm")
  cdm <- insertTNMLookUp(cdm, tableName = "tnm_look_up")

  tConceptIds <- cdm$tnm_look_up %>%
    dplyr::filter(.data$tnm_type %in% c("T0", "T1", "T2", "T3", "T4", "Ta", "Ti", "TX")) %>%
    dplyr::pull(.data$tnm_concept_id)

  nConceptIds <- cdm$tnm_look_up %>%
    dplyr::filter(.data$tnm_type %in% c("N0", "N1", "N2", "N3", "N4", "NX")) %>%
    dplyr::pull(.data$tnm_concept_id)

  mConceptIds <- cdm$tnm_look_up %>%
    dplyr::filter(.data$tnm_type %in% c("M0", "M1", "MX")) %>%
    dplyr::pull(.data$tnm_concept_id)

  stageConceptIds <- cdm$tnm_look_up %>%
    dplyr::filter(.data$tnm_type %in% c(
      "Stage-1", "Stage-1A", "Stage-1B", "Stage-1C", "Stage-1E", "Stage-1S",
      "Stage-2", "Stage-2A", "Stage-2B", "Stage-2C", "Stage-2E", "Stage-3",
      "Stage-3A", "Stage-3B", "Stage-3C", "Stage-3D", "Stage-4", "Stage-4A",
      "Stage-4B", "Stage-4C")
    ) %>%
    dplyr::pull(.data$tnm_concept_id)

  table %>%
    dplyr::inner_join(
      cdm$measurement,
      dplyr::join_by(subject_id == person_id)
    ) %>%
    dplyr::inner_join(
      cdm$tnm_look_up,
      dplyr::join_by(measurement_concept_id == tnm_concept_id)
    ) %>%
    dplyr::filter(
      .data$measurement_date >= .data$cohort_start_date,
      .data$measurement_date <= .data$cohort_end_date,
    ) %>%
    dplyr::group_by(
      .data$cohort_definition_id,
      .data$subject_id,
      .data$cohort_start_date,
      .data$cohort_end_date
    ) %>%
    dplyr::mutate(
      latest_t = dplyr::case_when(
        measurement_concept_id %in% tConceptIds &
          .data$measurement_date == max(measurement_date,na.rm = TRUE) ~ as.Date(measurement_date),
        .default = NA
      ),
      t = dplyr::case_when(
        measurement_concept_id %in% tConceptIds &
          .data$measurement_date == max(measurement_date, na.rm = TRUE) ~ tnm_type,
        .default = NA
      )) %>%
    dplyr::compute() %>%
    dplyr::mutate(
      latest_n = dplyr::case_when(
        measurement_concept_id %in% nConceptIds &
          .data$measurement_date == max(measurement_date, na.rm = TRUE) ~ as.Date(measurement_date),
        .default = NA
      ),
      n = dplyr::case_when(
        measurement_concept_id %in% nConceptIds &
          .data$measurement_date == max(measurement_date, na.rm = TRUE) ~ tnm_type,
        .default = NA
      )
    ) %>%
    dplyr::compute() %>%
    dplyr::mutate(
      latest_m = dplyr::case_when(
        measurement_concept_id %in% mConceptIds &
          .data$measurement_date == max(measurement_date, na.rm = TRUE) ~ as.Date(measurement_date),
        .default = NA
      ),
      m = dplyr::case_when(
        measurement_concept_id %in% mConceptIds &
          .data$measurement_date == max(measurement_date, na.rm = TRUE) ~ tnm_type,
        .default = NA
      )
    ) %>%
    dplyr::compute() %>%
    dplyr::mutate(
      latest_stage = dplyr::case_when(
        measurement_concept_id %in% stageConceptIds &
          .data$measurement_date == max(measurement_date, na.rm = TRUE) ~ as.Date(measurement_date),
        .default = NA
      ),
      stage = dplyr::case_when(
        measurement_concept_id %in% stageConceptIds &
          .data$measurement_date == max(measurement_date, na.rm = TRUE) ~ tnm_type,
        .default = NA
      )
    ) %>%
    dplyr::compute() %>%
    dplyr::ungroup() %>%
    dplyr::select(
      "cohort_definition_id", "subject_id", "cohort_start_date", "cohort_end_date",
      "t", "latest_t", "n", "latest_n", "m", "latest_m", "stage", "latest_stage") %>%
    dplyr::distinct() %>%
    dplyr::group_by(
      .data$cohort_definition_id,
      .data$subject_id,
      .data$cohort_start_date,
      .data$cohort_end_date
    ) %>%
    dplyr::summarise_all(max, na.rm = TRUE) %>%
    dplyr::ungroup() %>%
    dplyr::compute()
}

filterTNM <- function(table) {
  # Filter TNM
  table %>%
    dplyr::filter(
      .data$stage %in% c(
        "Stage-3B", "Stage-3C", "Stage-3D", "Stage-4", "Stage-4A", "Stage-4B", "Stage-4C") |
        .data$m == "M1" |
        (.data$m == "M0" & .data$t %in% c("T3", "T4") & .data$n == "N2") |
        (.data$m == "M0" & .data$t %in% c("T3", "T4") & .data$n == "N3")
    ) %>%
    dplyr::mutate(
      latest_tnm = pmax(.data$latest_t, .data$latest_n, .data$latest_m, .data$latest_stage, na.rm = TRUE)
    ) %>%
    dplyr::compute()
}

intersectTreatment_tnm <- function(table, treatmentCohortTableName) {
  cdm <- attr(table, "cdm")
  # Intersect treatment
  table %>%
    dplyr::inner_join(
      cdm[[treatmentCohortTableName]],
      dplyr::join_by(subject_id == subject_id),
      suffix = c("_nsclc", "_treatment")
    ) %>%
    dplyr::filter(abs(!!CDMConnector::datediff("cohort_start_date_treatment", "cohort_start_date_nsclc")) <= 180) %>%
    dplyr::mutate(n_days = !!CDMConnector::datediff("latest_tnm", "cohort_start_date_treatment")) %>%
    dplyr::filter(n_days >= 0) %>%
    dplyr::group_by(.data$cohort_definition_id_nsclc, .data$subject_id) %>%
    dplyr::filter(.data$n_days == min(.data$n_days)) %>%
    dplyr::ungroup() %>%
    dplyr::select("cohort_definition_id_nsclc", "subject_id", "cohort_start_date_treatment", "cohort_end_date_nsclc") %>%
    dplyr::rename(
      cohort_definition_id = "cohort_definition_id_nsclc",
      cohort_start_date = "cohort_start_date_treatment",
      cohort_end_date = "cohort_end_date_nsclc"
    ) %>%
    dplyr::distinct() %>%
    dplyr::compute()
}

intersectTreatment <- function(table, treatmentCohortTableName) {
  cdm <- attr(table, "cdm")
  # Intersect treatment
  table %>%
    dplyr::inner_join(
      cdm[[treatmentCohortTableName]],
      dplyr::join_by(subject_id == subject_id),
      suffix = c("_nsclc", "_treatment")
    ) %>%
    dplyr::filter(abs(!!CDMConnector::datediff("cohort_start_date_treatment", "cohort_start_date_nsclc")) <= 180) %>%
    dplyr::select("cohort_definition_id_nsclc", "subject_id", "cohort_start_date_treatment", "cohort_end_date_nsclc") %>%
    dplyr::rename(
      cohort_definition_id = "cohort_definition_id_nsclc",
      cohort_start_date = "cohort_start_date_treatment",
      cohort_end_date = "cohort_end_date_nsclc"
    ) %>%
    dplyr::distinct() %>%
    dplyr::compute()
}

createLSCCohortTable <- function(cdm, cohortTableName, targetCohortTableName, treatmentCohortTableName) {
  cdm[[targetCohortTableName]] <- cdm[[cohortTableName]] %>%
    addTNM() %>%
    filterTNM() %>%
    intersectTreatment_tnm(treatmentCohortTableName) %>%
    dplyr::compute(name = targetCohortTableName, temporary = FALSE, overwrite = TRUE) %>%
    omopgenerics::newCohortTable()
  return(cdm)
}
