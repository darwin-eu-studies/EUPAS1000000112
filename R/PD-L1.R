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

measurementClassification <- function(table, conceptId = 718584) {
  cdm <- attr(table, "cdm")
  res <- cdm[["person"]] %>%
    dplyr::inner_join(table, dplyr::join_by(person_id == subject_id)) %>%
    dplyr::inner_join(cdm[["measurement"]], dplyr::join_by(person_id == person_id)) %>%
    dplyr::filter(.data$measurement_concept_id %in% conceptId) %>%
    dplyr::select("measurement_concept_id", "cohort_definition_id", "value_as_number") %>%
    dplyr::group_by(.data$measurement_concept_id, .data$cohort_definition_id, .data$value_as_number) %>%
    dplyr::mutate(group1 = dplyr::case_when(
      .data$value_as_number < 1 ~ "<1",
      .data$value_as_number >= 1 ~ ">=1"
    )) %>%
    dplyr::mutate(group2 = dplyr::case_when(
      .data$value_as_number < 5 ~ "<5",
      .data$value_as_number >= 5 ~ ">=5"
    )) %>%
    dplyr::mutate(group3 = dplyr::case_when(
      .data$value_as_number < 50 ~ "<50",
      .data$value_as_number >= 50 ~ ">=50"
    )) %>%
    dplyr::ungroup() %>%
    dplyr::collect()

  g1 <- res %>%
    dplyr::group_by(.data$measurement_concept_id, .data$cohort_definition_id, .data$group1) %>%
    dplyr::summarise(count = dplyr::n(), .groups = "drop") %>%
    dplyr::rename(group = "group1") %>%
    dplyr::ungroup()

  g2 <- res %>%
    dplyr::group_by(.data$measurement_concept_id, .data$cohort_definition_id, .data$group2) %>%
    dplyr::summarise(count = dplyr::n(), .groups = "drop") %>%
    dplyr::rename(group = "group2") %>%
    dplyr::ungroup()

  g3 <- res %>%
    dplyr::group_by(.data$measurement_concept_id, .data$cohort_definition_id, .data$group3) %>%
    dplyr::summarise(count = dplyr::n(), .groups = "drop") %>%
    dplyr::rename(group = "group3") %>%
    dplyr::ungroup()

  df <- dplyr::bind_rows(g1, g2, g3) %>%
    dplyr::arrange(.data$cohort_definition_id, .data$group, .data$count) %>%
    dplyr::inner_join(
      cohortResults$cohortSet, join_by(cohort_definition_id == cohort_definition_id)) %>%
    dplyr::select("measurement_concept_id", "cohort_name", "group", "count")

  nUnderFive <- df %>%
    dplyr::filter(.data$count < 5) %>%
    nrow()

  message(sprintf("Censoring %s counts <5 to 5.", nUnderFive))

  df <- df %>%
    dplyr::mutate(count = dplyr::case_when(
      .data$count < 5 ~ 5,
      .default = .data$count
    ))
}
