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

# This script assumes you have ran CodeToRun-CohortMethod.R first. And expects
# Patient level files to be present in: <outputFolder>/CohortMethod/patient-level-files/

# Patient-Level intermediate results folder for CohortMethod
# i.e. "./CohortMethod/patient-level-files/"
cmOutput <- "..."

# Output folder to write csv-files to
# I.e. "./output/"
outputFolder <- "..."

getKMCounts <- function(filePath, nDays = c(365, 730, 1095, 1461)) {
  df <- readRDS(filePath)

  counts <- lapply(nDays, function(interval) {
    data.frame(
      comparator = df %>%
        filter(
          .data$treatment == 0,
          .data$riskEnd >= interval
        ) %>%
        nrow(),
      target = df %>%
        filter(
          .data$treatment == 1,
          .data$riskEnd >= interval
        ) %>%
        nrow()
    )
  }) %>%
    dplyr::bind_rows()

  data.frame(
    days = nDays,
    count_target = counts$target,
    count_comparator = counts$comparator
  )
}

result <- getKMCounts(file.path(cmOutput, "./StratPop_l1_s1_p1_t101_c104_s1_o1.rds"), nDays = c(0, 365, 730, 1095, 1460, 1461))
write.csv(result, file.path(outputFolder, "pembro-km-counts-4-years.csv"))

result <- getKMCounts(file.path(cmOutput, "./StratPop_l1_s1_p1_t101_c104_s1_o1.rds"), nDays = c(0, 250, 500, 750, 1000))
write.csv(result, file.path(outputFolder, "pembro-km-counts-1k.csv"))
