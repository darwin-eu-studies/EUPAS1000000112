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

library(dplyr)
library(ggplot2)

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

df <- survData %>%
  dplyr::filter(
    .data$ANALYSIS_ID == 1,
    .data$TARGET_ID == 101
  ) %>%
  dplyr::mutate(time = .data$TIME_DAY / 365.25)

data <- data.frame(
  estimate = c(df$TARGET_SURVIVAL, df$COMPARATOR_SURVIVAL),
  ub = c(df$TARGET_SURVIVAL_UB, df$COMPARATOR_SURVIVAL_UB),
  lb = c(df$TARGET_SURVIVAL_LB, df$COMPARATOR_SURVIVAL_LB),
  type = c(rep("target", length(df$TARGET_SURVIVAL)), rep("comparator", length(df$TARGET_SURVIVAL))),
  time = df$time
)

ggplot(data = data, mapping = aes(x = time, y = estimate, colour = type)) +
  geom_line(linewidth = 1) +
  geom_ribbon(mapping = aes(ymin = lb, ymax = ub, fill = type), alpha = 0.5) +
  labs(
    y = "Survival probability",
    x = "Time in years"
  ) +
  scale_fill_manual(name = "", values = c("comparator" = "#C93D38", "target" = "#3116CE")) +
  scale_colour_manual(name = "", values = c("comparator" = "#C93D38", "target" = "#3116CE")) +
  theme(legend.position = "top")
