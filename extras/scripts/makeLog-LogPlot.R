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

stage_3b <- omopgenerics::importSummarisedResult("./inst/shiny-survival-rerun/data/survival/nsclc_3b/")
stage_4 <- omopgenerics::importSummarisedResult("./inst/shiny-survival-rerun/data/survival/nsclc_4/")
stage_3b4 <- omopgenerics::importSummarisedResult("./inst/shiny-survival-rerun/data/survival/nsclc_3b_4/")

plotCustomSurvival <- function(data, title = "") {
  df <- data %>%
    customTidy() %>%
    mutate(
      time = as.numeric(.data$time),
      Treatment = case_when(
        .data$target_cohort == "exclusive_chemo_cohort" ~ "Exclusive Chemotherapy",
        .data$target_cohort == "niv_ipi_combination_cohort" ~ "Nivolumab + Ipilimumab",
        .data$target_cohort == "nivo_cohort" ~ "Nivolumab",
        .data$target_cohort == "pembro_cohort" ~ "Pembrolizumab",
        .default = ""
      )
    ) %>%
    filter(
      # Filter settings
      .data$Treatment != "",
      .data$sex == "overall",
      .data$age_group == "overall",
      .data$pdl1 == "overall",
      !is.na(.data$time),
      !is.na(.data$estimate)
    )

  ggplot(data = df, mapping = aes(x = log(time), y = log(-log(estimate)), colour = Treatment)) +
    geom_line(size = 1) +
    geom_ribbon(
      mapping = aes(
        ymin = log(-log(estimate_95CI_lower)),
        ymax = log(-log(estimate_95CI_upper)),
        x = log(time),
        fill = Treatment
      ),
      alpha = 0.15,
      linetype = 0
    ) +
    labs(
      title = title,
      x = "log Time (years)",
      y = "log-log Estimate"
    )
}

gg <- plotCustomSurvival(stage_3b, title = "Stage 3b")
ggsave(filename = "./dev/log-log-KM-stage-3b.png", plot = gg, width = 5, height = 3)

gg <- plotCustomSurvival(stage_4, title = "Stage 4")
ggsave(filename = "./dev/log-log-KM-stage-4.png", plot = gg, width = 5, height = 3)

gg <- plotCustomSurvival(stage_3b4, title = "Stage 3b & 4")
ggsave(filename = "./dev/log-log-KM-stage-3b-4.png", plot = gg, width = 5, height = 3)
