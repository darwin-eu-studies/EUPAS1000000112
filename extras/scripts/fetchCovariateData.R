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

con <- DatabaseConnector::connect(
  DatabaseConnector::createConnectionDetails(
    dbms = "sqlite",
    server = "./inst/shiny-survival-rerun/data/db.sqlite"
  )
)

survData <- DatabaseConnector::renderTranslateQuerySql(
  connection = con,
  sql = "SELECT * FROM cm_kaplan_meier_dist"
)

library(dplyr)

survData %>%
  filter(.data$TARGET_ID == 101 & .data$ANALYSIS_ID == 1) %>%
  select("TIME_DAY", "TARGET_AT_RISK", "COMPARATOR_AT_RISK") %>%
  filter(!is.na(.data$TARGET_AT_RISK))

df <- DatabaseConnector::renderTranslateQuerySql(
  connection = con,
  sql = "
      SELECT
        cm_covariate.analysis_id,
        cg_cohort_definition.cohort_name,
        cm_covariate.covariate_name,
        cm_covariate_balance.database_id,
        cm_covariate_balance.target_id,
        cm_covariate_balance.comparator_id,
        cm_covariate_balance.mean_before,
        cm_covariate_balance.mean_after,
        cm_covariate_balance.std_diff_before,
        cm_covariate_balance.target_mean_before,
        cm_covariate_balance.target_mean_after,
        cm_covariate_balance.target_std_diff,
        cm_covariate_balance.comparator_mean_before,
        cm_covariate_balance.comparator_mean_after,
        cm_covariate_balance.comparator_std_diff,
        cm_covariate_balance.target_comparator_std_diff
      FROM cm_covariate_balance
      INNER JOIN cm_covariate
        ON cm_covariate_balance.covariate_id = cm_covariate.covariate_id
        AND cm_covariate_balance.analysis_id = cm_covariate.analysis_id
        AND cm_covariate_balance.database_id = cm_covariate.database_id
      INNER JOIN cg_cohort_definition
        ON cm_covariate_balance.target_id = cg_cohort_definition.cohort_definition_id
    "
)

names(df) <- tolower(names(df))


df %>%
  filter(.data$analysis_id == 1) %>%
  select(-"analysis_id", -"database_id", -"target_id", -"comparator_id") %>%
  openxlsx::write.xlsx("covarites.xlsx")
