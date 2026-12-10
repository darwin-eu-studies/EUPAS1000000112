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

library(DatabaseConnector)
library(dplyr)
library(ggplot2)

con <- DatabaseConnector::connect(
  DatabaseConnector::createConnectionDetails(
    dbms = "sqlite",
    server = "./inst/shiny-survival-rerun/data/db.sqlite"
  )
)

df <- renderTranslateQuerySql(
  connection = con,
  sql = "
  SELECT
    cm_shared_covariate_balance.database_id,
    cm_covariate.covariate_name,
    cm_shared_covariate_balance.target_mean_before,
    cm_shared_covariate_balance.target_mean_after,
    cm_shared_covariate_balance.comparator_mean_before,
    cm_shared_covariate_balance.comparator_mean_after,
    cm_shared_covariate_balance.std_diff_before,
    cm_shared_covariate_balance.std_diff_after
  FROM cm_shared_covariate_balance
  JOIN cm_covariate
    ON cm_shared_covariate_balance.covariate_id = cm_covariate.covariate_id
    AND cm_shared_covariate_balance.analysis_id = cm_covariate.analysis_id
  WHERE
    cm_shared_covariate_balance.analysis_id == 1
    AND cm_shared_covariate_balance.target_id == 103
  ;"
)

maxSDM <- renderTranslateQuerySql(
  connection = con,
  sql = "
  SELECT DISTINCT
    max_sdm
  FROM
    cm_diagnostics_summary
  WHERE
    cm_diagnostics_summary.analysis_id == 1
    AND cm_diagnostics_summary.target_id == 103
  ;"
)

maxSDM <- maxSDM$MAX_SDM

gg <- ggplot(data = df, mapping = aes(x = abs(STD_DIFF_BEFORE), y = abs(STD_DIFF_AFTER))) +
  geom_point(colour = "#0000FF") +
  labs(
    x = "Before propensity score adjustment",
    y = "After propensity score adjustment",
    caption = sprintf("Max SDM Statistic: %s", round(maxSDM, 4))
  ) +
  xlim(0, 0.7) +
  ylim(0, 0.7) +
  geom_abline(intercept = 0, slope = 1, linetype = 2) +
  coord_fixed(ratio = 1)

ggsave(filename = "./dev/niv+ipi-covar-balance.png", plot = gg, width = 5, height = 5)
