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
    server = "./data/db.sqlite"
  )
)

df <- DatabaseConnector::renderTranslateQuerySql(
  connection = con,
  sql = "
  SELECT
    cm_analysis.analysis_id,
    cm_analysis.description,
    cg_cohort_definition.cohort_name,
    cm_result.RR,
    cm_result.CI_95_LB,
    cm_result.CI_95_UB,
    cm_diagnostics_summary.balance_diagnostic,
    cm_diagnostics_summary.shared_balance_diagnostic,
    cm_diagnostics_summary.equipoise_diagnostic,
    cm_diagnostics_summary.mdrr_diagnostic,
    cm_diagnostics_summary.attrition_diagnostic,
    cm_diagnostics_summary.generalizability_diagnostic,
    cm_diagnostics_summary.ease_diagnostic,
    cm_diagnostics_summary.max_sdm,
    cm_diagnostics_summary.shared_max_sdm,
    cm_diagnostics_summary.equipoise,
    cm_diagnostics_summary.mdrr,
    cm_diagnostics_summary.attrition_fraction,
    cm_diagnostics_summary.generalizability_max_sdm,
    cm_diagnostics_summary.ease
  FROM cm_result
  INNER JOIN cm_analysis
    ON cm_result.analysis_id = cm_analysis.analysis_id
  INNER JOIN cm_diagnostics_summary
    ON cm_result.analysis_id = cm_diagnostics_summary.analysis_id
    AND cm_result.target_id = cm_diagnostics_summary.target_id
    AND cm_result.comparator_id = cm_diagnostics_summary.comparator_id
    AND cm_result.outcome_id = cm_diagnostics_summary.outcome_id
  INNER JOIN cg_cohort_definition
    ON cg_cohort_definition.cohort_definition_id = cm_result.target_id
  "
)

names(df) <- tolower(names(df))

df <- df %>%
  filter(endsWith(.data$description, "Score Matching")) %>%
  mutate(
    `Passed Diagnostics` = case_when(
      .data$balance_diagnostic %in% c("NOT EVALUATED", "PASS")
      & .data$shared_balance_diagnostic %in% c("NOT EVALUATED", "PASS")
      & .data$equipoise_diagnostic %in% c("NOT EVALUATED", "PASS")
      & .data$mdrr_diagnostic %in% c("NOT EVALUATED", "PASS")
      & .data$attrition_diagnostic %in% c("NOT EVALUATED", "PASS")
      & .data$generalizability_diagnostic %in% c("NOT EVALUATED", "PASS")
      & .data$ease_diagnostic %in% c("NOT EVALUATED", "PASS") ~ "Yes",
      .default = "No"
    )
  )

library(ggplot2)

gg <- ggplot(data = df) +
  geom_point(mapping = aes(x = rr, y = cohort_name, colour = `Passed Diagnostics`), size = 2.5, shape = 15) +
  geom_segment(mapping = aes(x = ci_95_lb, xend = ci_95_ub, y = cohort_name, colour = `Passed Diagnostics`), size = 1) +
  geom_errorbarh(mapping = aes(xmin = ci_95_lb, xmax = ci_95_ub, y = cohort_name, colour = `Passed Diagnostics`), height = 0.1, size = 1) +
  scale_x_log10(
    "Effect size (Hazard Ratio)",
    breaks = c(0.25, 0.5, 1, 2, 4),
    labels = c(0.25, 0.5, 1, 2, 4)
  ) +
  geom_vline(mapping = aes(xintercept = 1)) +
  coord_cartesian(xlim = c(0.25, 4)) +
  theme(axis.title.y = element_blank()) +
  labs(
    title = "Effect Size Compared to Chemotherapies",
    caption = sprintf(
      "Chemotherapies include: Vinorelbine, Pemetrexed, Paclitaxel, Gemcitabine, Docetaxel, Cisplatin, Carboplatin"
    )
  )

ggsave(filename = "forest_plot.png", plot = gg)

t <- df %>%
  select(
    -"analysis_id", -"description", -"balance_diagnostic", -"shared_balance_diagnostic",
    -"equipoise_diagnostic", -"mdrr_diagnostic", -"attrition_diagnostic",
    -"generalizability_diagnostic", -"ease_diagnostic", -"ease", -"attrition_fraction",
  ) %>%
  rename(
    Target = "cohort_name",
    `Risk Ratio` = "rr",
    `Confidence Interval (95%) Lower Bounds` = "ci_95_lb",
    `Confidence Interval (95%) Upper Bounds` = "ci_95_ub",
    `Covariate Balance Max SDM (<= 0.1)` = "max_sdm",
    `Shared Covariate Balance Max SDM (<= 0.1)` = "shared_max_sdm",
    `Equipoise (>=0.2)` = "equipoise",
    `MDRR (<=10)` = "mdrr",
    `Generalizability Max SDM (<=1)` = "generalizability_max_sdm"
  ) %>%
  gt::gt()

gt::gtsave(t, "diagnostics.docx")
