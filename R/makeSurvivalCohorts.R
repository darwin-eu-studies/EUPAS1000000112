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

makePembroNivo <- function(cdm, cohortSet, nsclcCohort) {
  # Pembrolizumab, Nivolumab
  pembro <- cohortSet %>%
    filter(.data$cohort_name == "pembrolizumab")

  nivo <- cohortSet %>%
    filter(.data$cohort_name == "nivolumab")

  cdm$pembro <- cdm$treatment_cohort_table %>%
    dplyr::filter(.data$cohort_definition_id %in% pembro$cohort_definition_id) %>%
    dplyr::compute(name = "pembro", temporary = FALSE)

  cdm <- createLSCCohortTable(
    cdm = cdm,
    cohortTableName = nsclcCohort,
    targetCohortTableName = "pembro_cohort",
    treatmentCohortTableName = "pembro"
  )

  cdm$pembro_cohort <- cdm$pembro_cohort %>%
    dplyr::mutate(cohort_definition_id = 101) %>%
    addPdl1() %>%
    PatientProfiles::addAge(
      indexDate = "cohort_start_date",
      ageGroup = list(
        "18-64" = c(18, 64),
        "65-79" = c(65, 79),
        ">=80" = c(80, Inf)
      )
    ) %>%
    PatientProfiles::addSex() %>%
    dplyr::distinct() %>%
    dplyr::compute(name = "pembro_cohort", temporary = FALSE, overwrite = TRUE) %>%
    omopgenerics::newCohortTable(
      cohortSetRef = data.frame(
        cohort_definition_id = 101,
        cohort_name = "pembro_cohort"
      ), cohortAttritionRef = NULL, cohortCodelistRef = NULL
    )

  cdm$nivo <- cdm$treatment_cohort_table %>%
    dplyr::filter(.data$cohort_definition_id %in% nivo$cohort_definition_id) %>%
    dplyr::compute(name = "nivo", temporary = FALSE)

  cdm <- createLSCCohortTable(
    cdm = cdm,
    cohortTableName = nsclcCohort,
    targetCohortTableName = "nivo_cohort",
    treatmentCohortTableName = "nivo"
  )

  cdm$nivo_cohort <- cdm$nivo_cohort %>%
    dplyr::mutate(cohort_definition_id = 102) %>%
    dplyr::distinct() %>%
    addPdl1() %>%
    PatientProfiles::addAge(
      indexDate = "cohort_start_date",
      ageGroup = list(
        "18-64" = c(18, 64),
        "65-79" = c(65, 79),
        ">=80" = c(80, Inf)
      )
    ) %>%
    PatientProfiles::addSex() %>%
    dplyr::distinct() %>%
    dplyr::compute(name = "nivo_cohort", temporary = FALSE, overwrite = TRUE) %>%
    omopgenerics::newCohortTable(
      cohortSetRef = data.frame(
        cohort_definition_id = 102,
        cohort_name = "nivo_cohort"
      ), cohortAttritionRef = NULL, cohortCodelistRef = NULL
    )
  return(cdm)
}

makeNivoIpilCombination <- function(cdm, cohortSet, nsclcCohort) {
  # Nivolumab + Ipilimumab
  nivIpi <- cohortSet %>%
    filter(.data$cohort_name %in% c("nivolumab", "ipilimumab"))

  cdm$niv_ipi <- cdm$treatment_cohort_table %>%
    dplyr::filter(.data$cohort_definition_id %in% nivIpi$cohort_definition_id) %>%
    dplyr::compute(name = "niv_ipi", temporary = FALSE)

  cdm <- createLSCCohortTable(
    cdm = cdm,
    cohortTableName = nsclcCohort,
    targetCohortTableName = "niv_ipi_cohort",
    treatmentCohortTableName = "niv_ipi"
  )

  cdm$niv_ipi_combination_cohort <- cdm$niv_ipi_cohort %>%
    dplyr::mutate(cohort_definition_id = 103) %>%
    omopgenerics::newCohortTable(
      cohortSetRef = data.frame(
        cohort_definition_id = 103,
        cohort_name = "niv_ipi_combination_cohort"
      ), cohortAttritionRef = NULL, cohortCodelistRef = NULL
    ) %>%
    dplyr::mutate(
      start_date = !!CDMConnector::dateadd(date = "cohort_start_date", number = 42, interval = "day")
    ) %>%
    dplyr::union_all(cdm$niv_ipi) %>%
    dplyr::group_by(.data$subject_id) %>%
    dplyr::mutate(start_date = dplyr::case_when(
      is.na(.data$start_date) ~ min(.data$start_date, na.rm = TRUE),
      .default = .data$start_date
    )) %>%
    dplyr::filter(
      !is.na(.data$start_date),
      .data$cohort_start_date <= .data$start_date
    ) %>%
    # omopgenerics::recordCohortAttrition(reason = "Within 42 days after TNM.") %>%
    dplyr::mutate(
      cohort_start_date = min(.data$cohort_start_date, na.rm = TRUE),
      cohort_end_date = max(.data$cohort_end_date, na.rm = TRUE)
    ) %>%
    dplyr::select(-"start_date") %>%
    dplyr::compute(name = "niv_ipi_combination_cohort", temporary = FALSE)

  cdm$combination_pop <- cdm$niv_ipi_combination_cohort %>%
    dplyr::group_by(.data$subject_id, .data$cohort_definition_id) %>%
    # Count cohort_definition_id per subject => 3 records, with atleast 1 for:
    # Nivo, Ipi, NSCLC (actual counts don't matter, but rows do)
    dplyr::count() %>%
    dplyr::ungroup() %>%
    dplyr::group_by(.data$subject_id) %>%
    # Count again, but only for subject (n == Number of distinct rows => niv, ipi, nsclc)
    dplyr::count() %>%
    # Get people that have 3 rows, thus combination
    dplyr::filter(n == 3) %>%
    dplyr::compute(name = "combination_pop", temporary = FALSE)

  cdm$niv_ipi_combination_cohort <- cdm$niv_ipi_combination_cohort %>%
    dplyr::inner_join(
      cdm$combination_pop, by = dplyr::join_by(subject_id == subject_id)
    ) %>%
    dplyr::select(-"n") %>%
    dplyr::mutate(cohort_definition_id = 103) %>%
    dplyr::distinct() %>%
    addPdl1() %>%
    PatientProfiles::addAge(
      indexDate = "cohort_start_date",
      ageGroup = list(
        "18-64" = c(18, 64),
        "65-79" = c(65, 79),
        ">=80" = c(80, Inf)
      )
    ) %>%
    PatientProfiles::addSex() %>%
    dplyr::mutate(cohort_definition_id = 103) %>%
    dplyr::distinct() %>%
    dplyr::compute(name = "niv_ipi_combination_cohort", temporary = FALSE, overwrite = TRUE) %>%
    omopgenerics::newCohortTable(
      cohortSetRef = data.frame(
        cohort_definition_id = 103,
        cohort_name = "niv_ipi_combination_cohort"
      ), cohortAttritionRef = NULL, cohortCodelistRef = NULL
    ) %>%
    omopgenerics::recordCohortAttrition(reason = "In combination")
  return(cdm)
}

makeExclusiveChemo <- function(cdm, cohortSet, nsclcCohort) {
  immunoSubjects <- cdm$immuno_cohort_table %>%
    dplyr::pull(.data$subject_id) %>%
    unique()

  n <- cdm$chemo_cohort_table %>%
    dplyr::group_by(.data$subject_id) %>%
    dplyr::summarise(n = dplyr::n()) %>%
    dplyr::pull()

  a <- data.frame(
    subjects = length(n),
    records = sum(n),
    reason = "Chemo Init"
  )

  # Exclusively Chemo
  cdm <- createLSCCohortTable(
    cdm = cdm,
    cohortTableName = nsclcCohort,
    targetCohortTableName = "exclusive_chemo_cohort",
    treatmentCohortTableName = "chemo_cohort_table"
  )

  n <- cdm$exclusive_chemo_cohort %>%
    dplyr::group_by(.data$subject_id) %>%
    dplyr::summarise(n = dplyr::n()) %>%
    dplyr::pull()

  a <- dplyr::bind_rows(
    a,
    data.frame(
      subjects = length(n),
      records = sum(n),
      reason = "NSCLC, TNM assertions"
    )
  )

  cdm$exclusive_chemo_cohort <- cdm$exclusive_chemo_cohort %>%
    dplyr::filter(!.data$subject_id %in% immunoSubjects) %>%
    dplyr::compute(name = "exclusive_chemo_cohort", temporary = FALSE)

  n <- cdm$exclusive_chemo_cohort %>%
    dplyr::group_by(.data$subject_id) %>%
    dplyr::summarise(n = dplyr::n()) %>%
    dplyr::pull()

  a <- dplyr::bind_rows(
    a,
    data.frame(
      subjects = length(n),
      records = sum(n),
      reason = "Filter subjects that received Immunotherapy"
    )
  )

  cdm$exclusive_chemo_cohort <- cdm$exclusive_chemo_cohort %>%
    dplyr::mutate(cohort_definition_id = 104) %>%
    omopgenerics::newCohortTable(
      cohortSetRef = data.frame(
        cohort_definition_id = 104,
        cohort_name = "exclusive_chemo_cohort"
      ), cohortAttritionRef = NULL, cohortCodelistRef = NULL
    ) %>%
    dplyr::group_by(.data$subject_id) %>%
    dplyr::mutate(
      min_start_date = min(.data$cohort_start_date)
    ) %>%
    dplyr::mutate(
      window_end = !!CDMConnector::dateadd(date = "min_start_date", number = 42, interval = "day")
    ) %>%
    dplyr::ungroup() %>%
    dplyr::filter(
      .data$cohort_start_date <= .data$window_end
    ) %>%
    dplyr::distinct() %>%
    omopgenerics::recordCohortAttrition(reason = "Within 42 days after TNM.") %>%
    dplyr::compute(name = "exclusive_chemo_cohort", temporary = FALSE) %>%
    dplyr::select(-"window_end", -"min_start_date")

  n <- cdm$exclusive_chemo_cohort %>%
    dplyr::group_by(.data$subject_id) %>%
    dplyr::summarise(n = dplyr::n()) %>%
    dplyr::pull()

  a <- dplyr::bind_rows(
    a,
    data.frame(
      subjects = length(n),
      records = sum(n),
      reason = "Make formal cohort table"
    )
  )

  cdm$exclusive_chemo_cohort <- cdm$exclusive_chemo_cohort %>%
    dplyr::mutate(cohort_definition_id = 104) %>%
    addPdl1() %>%
    PatientProfiles::addAge(
      indexDate = "cohort_start_date",
      ageGroup = list(
        "18-64" = c(18, 64),
        "65-79" = c(65, 79),
        ">=80" = c(80, Inf)
      )
    ) %>%
    PatientProfiles::addSex() %>%
    dplyr::distinct() %>%
    dplyr::compute(name = "exclusive_chemo_cohort", temporary = FALSE, overwrite = TRUE)

  n <- cdm$exclusive_chemo_cohort %>%
    dplyr::group_by(.data$subject_id) %>%
    dplyr::summarise(n = dplyr::n()) %>%
    dplyr::pull()

  a <- dplyr::bind_rows(
    a,
    data.frame(
      subjects = length(n),
      records = sum(n),
      reason = "Add strata"
    )
  )

  print(a)

  return(cdm)
}

addPdl1 <- function(table, conceptId = 718584) {
  table %>%
    dplyr::left_join(
      cdm[["measurement"]] %>%
        dplyr::filter(.data$measurement_concept_id == 718584) %>%
        dplyr::select("person_id", "value_as_number") %>%
        dplyr::group_by(.data$person_id) %>%
        dplyr::summarise(value_as_number = max(.data$value_as_number, na.rm = TRUE)),
      dplyr::join_by(subject_id == person_id)
    ) %>%
    dplyr::group_by(.data$subject_id, .data$cohort_definition_id, .data$value_as_number) %>%
    dplyr::mutate(pdl1 = dplyr::case_when(
      .data$value_as_number < 1 ~ "<1",
      .data$value_as_number >= 1 & .data$value_as_number <= 4 ~ "1-4",
      .data$value_as_number >= 5 & .data$value_as_number <= 49 ~ "5-49",
      .data$value_as_number >= 50 ~ ">=50",
      .default = "NA"
    )) %>%
    dplyr::ungroup() %>%
    dplyr::select("subject_id", "cohort_definition_id", "cohort_start_date", "cohort_end_date", "pdl1")
}

makeSurvivalCohorts <- function(cdm, cohortSet, nsclcCohort) {
  cdm <- makePembroNivo(cdm, cohortSet, nsclcCohort)
  cdm <- makeNivoIpilCombination(cdm, cohortSet, nsclcCohort)
  cdm <- makeExclusiveChemo(cdm, cohortSet, nsclcCohort)
  return(cdm)
}
