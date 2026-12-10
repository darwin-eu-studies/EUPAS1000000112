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

library(dplyr)
library(simtrial)

devtools::install_version("simtrial", version = "0.4.2")

computeRMST <- function(stratPopPath, rmean = Inf) {
  stratPop <- readRDS(stratPopPath)

  stratPop$y <- 0
  stratPop$y[stratPop$outcomeCount != 0] <- 1

  smallestMaxTime <- stratPop %>%
    dplyr::group_by(.data$treatment) %>%
    dplyr::summarise(time = max(.data$survivalTime)) %>%
    dplyr::pull(.data$time) %>%
    min()

  res <- simtrial:::rmst_two_arm(
    time_var = stratPop$survivalTime,
    event_var = stratPop$y,
    group_var = as.character(stratPop$treatment),
    trunc_time = min(c(rmean, smallestMaxTime))
  )
  res$rmst_per_arm$id <- stringr::str_extract(string = basename(stratPopPath), pattern = "t\\d+_c\\d+_s\\d+_o\\d+")
  res$rmst_diff$id <- stringr::str_extract(string = basename(stratPopPath), pattern = "t\\d+_c\\d+_s\\d+_o\\d+")
  return(res)
}

# Create outputFolder
dir.create(outputFolder, showWarnings = FALSE, recursive = TRUE)

res <- computeRMST(file.path(cmOutput, "./StratPop_l1_s1_p1_t101_c104_s1_o1.rds"), rmean = 365.25 * 4)
write.csv(res$rmst_per_arm, file = file.path(outputFolder, "./pembro-rmst_per_arm.csv"))
write.csv(res$rmst_diff, file = file.path(outputFolder, "./pembro-rmst_diff.csv"))

res <- computeRMST(file.path(cmOutput, "./StratPop_l1_s1_p1_t102_c104_s1_o1.rds"), rmean = 365.25 * 4)
write.csv(res$rmst_per_arm, file = file.path(outputFolder, "./nivo-rmst_per_arm.csv"))
write.csv(res$rmst_diff, file = file.path(outputFolder, "./nivo-rmst_diff.csv"))

res <- computeRMST(file.path(cmOutput, "./StratPop_l1_s1_p1_t103_c104_s1_o1.rds"), rmean = 365.25 * 4)
write.csv(res$rmst_per_arm, file = file.path(outputFolder, "./nivo_Ipi-rmst_per_arm.csv"))
write.csv(res$rmst_diff, file = file.path(outputFolder, "./nivo_Ipi-rmst_diff.csv"))
