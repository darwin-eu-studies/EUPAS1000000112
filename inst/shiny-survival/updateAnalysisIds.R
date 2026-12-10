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

updateIds <- function(files, id_1, id_2, db_id) {
  for (file in files) {
    df <- read.csv(file)

    if ("analysis_id" %in% names(df)) {
      df <- df %>%
        mutate(analysis_id = case_when(
          .data$analysis_id == 1 ~ id_1,
          .data$analysis_id == 2 ~ id_2,
          .default = .data$analysis_id
        ))

      if ("database_id" %in% names(df)) {
        df <- df %>%
          mutate(database_id = db_id)
      }
      write.csv(df, file, row.names = FALSE)
      message(sprintf("Updated: %s", file))
    } else {
      message(sprintf("Skipped: %s", file))
    }
  }
}

updateAnalysis <- function(path, label) {
  df <- read.csv(path)
  df$description <- sprintf("[%s] %s", label, df$description)
  write.csv(df, path, row.names = FALSE)
}

updateIds(
  files = list.files("./data/CohortMethod/Stage-3b/", full.names = TRUE),
  id_1 = 1,
  id_2 = 2,
  db_id = "NCR [Stage 3b]"
)

updateIds(
  files = list.files("./data/CohortMethod/Stage-4/", full.names = TRUE),
  id_1 = 3,
  id_2 = 4,
  db_id = "NCR [Stage 4]"
)

updateIds(
  files = list.files("./data/CohortMethod/Stage-3b-4/", full.names = TRUE),
  id_1 = 5,
  id_2 = 6,
  db_id = "NCR [Stage 3b & 4]"
)

updateAnalysis(path = "./data/CohortMethod/Stage-3b/cm_analysis.csv", label = "Stage 3b")
updateAnalysis(path = "./data/CohortMethod/Stage-4/cm_analysis.csv", label = "Stage 4")
updateAnalysis(path = "./data/CohortMethod/Stage-3b-4/cm_analysis.csv", label = "Stage 3b-4")
