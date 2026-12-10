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

getRMSTMonth <- function(summarisedResult, filePath) {
  t <- CohortSurvival::tableSurvival(data_3b_4, timeScale = "months")
  df <- as.data.frame(t)
}

data_3b_4 <- omopgenerics::bind(
  omopgenerics::importSummarisedResult(path = "./inst/shiny-survival-rerun/data/survival/nsclc_3b_4/pembro_cohort.csv"),
  omopgenerics::importSummarisedResult(path = "./inst/shiny-survival-rerun//data/survival/nsclc_3b_4/exclusive_chemo_cohort.csv"),
  omopgenerics::importSummarisedResult(path = "./inst/shiny-survival-rerun//data/survival/nsclc_3b_4/niv_ipi_combination_cohort.csv"),
  omopgenerics::importSummarisedResult(path = "./inst/shiny-survival-rerun//data/survival/nsclc_3b_4/nivo_cohort.csv")
)

data_3b <- omopgenerics::bind(
  omopgenerics::importSummarisedResult(path = "./inst/shiny-survival-rerun/data/survival/nsclc_3b/pembro_cohort.csv"),
  omopgenerics::importSummarisedResult(path = "./inst/shiny-survival-rerun/data/survival/nsclc_3b/exclusive_chemo_cohort.csv"),
  omopgenerics::importSummarisedResult(path = "./inst/shiny-survival-rerun/data/survival/nsclc_3b/niv_ipi_combination_cohort.csv"),
  omopgenerics::importSummarisedResult(path = "./inst/shiny-survival-rerun/data/survival/nsclc_3b/nivo_cohort.csv")
)

data_4 <- omopgenerics::bind(
  omopgenerics::importSummarisedResult(path = "./inst/shiny-survival-rerun/data/survival/nsclc_4/pembro_cohort.csv"),
  omopgenerics::importSummarisedResult(path = "./inst/shiny-survival-rerun/data/survival/nsclc_4/exclusive_chemo_cohort.csv"),
  omopgenerics::importSummarisedResult(path = "./inst/shiny-survival-rerun/data/survival/nsclc_4/niv_ipi_combination_cohort.csv"),
  omopgenerics::importSummarisedResult(path = "./inst/shiny-survival-rerun/data/survival/nsclc_4/nivo_cohort.csv")
)

CohortSurvival::tableSurvival(data_3b_4, timeScale = "months") |>
  gt::gtsave(filename = "./dev/stage_3b4-RMST-month.docx")

CohortSurvival::tableSurvival(data_3b, timeScale = "months") |>
  gt::gtsave(filename = "./dev/stage_3b-RMST-month.docx")

CohortSurvival::tableSurvival(data_4, timeScale = "months") |>
  gt::gtsave(filename = "./dev/stage_4-RMST-month.docx")
