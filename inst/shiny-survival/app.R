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

# fix for linux systems with weird rJava behaviour
if (is.null(getOption("java.parameters")))
  options(java.parameters = "-Xss512m")

source("./global.R")
library(DarwinShinyModules)
library(ShinyAppBuilder)
library(OhdsiShinyModules)
library(ResultModelManager)
library(ggplot2)
library(RSQLite)
library(visOmopResults)

data_3b_4 <- omopgenerics::bind(
  omopgenerics::importSummarisedResult(path = "./data/survival/nsclc_3b_4/pembro_cohort.csv"),
  omopgenerics::importSummarisedResult(path = "./data/survival/nsclc_3b_4/exclusive_chemo_cohort.csv"),
  omopgenerics::importSummarisedResult(path = "./data/survival/nsclc_3b_4/niv_ipi_combination_cohort.csv"),
  omopgenerics::importSummarisedResult(path = "./data/survival/nsclc_3b_4/nivo_cohort.csv")
)

data_3b <- omopgenerics::bind(
  omopgenerics::importSummarisedResult(path = "./data/survival/nsclc_3b/pembro_cohort.csv"),
  omopgenerics::importSummarisedResult(path = "./data/survival/nsclc_3b/exclusive_chemo_cohort.csv"),
  omopgenerics::importSummarisedResult(path = "./data/survival/nsclc_3b/niv_ipi_combination_cohort.csv"),
  omopgenerics::importSummarisedResult(path = "./data/survival/nsclc_3b/nivo_cohort.csv")
)

data_4 <- omopgenerics::bind(
  omopgenerics::importSummarisedResult(path = "./data/survival/nsclc_4/pembro_cohort.csv"),
  omopgenerics::importSummarisedResult(path = "./data/survival/nsclc_4/exclusive_chemo_cohort.csv"),
  omopgenerics::importSummarisedResult(path = "./data/survival/nsclc_4/niv_ipi_combination_cohort.csv"),
  omopgenerics::importSummarisedResult(path = "./data/survival/nsclc_4/nivo_cohort.csv")
)

formatData <- function(table) {
  gg <- CohortSurvival::plotSurvival(table)
  table <- gg$data
  table %>%
    # omopgenerics::tidy() %>%
    dplyr::filter(
      .data$target_cohort %in% c("exclusive_chemo_cohort", "niv_ipi_combination_cohort", "nivo_cohort", "pembro_cohort")
    ) %>%
    mutate(
      time = as.numeric(.data$time) / 365,
      target_cohort = case_when(
        .data$target_cohort == "exclusive_chemo_cohort" ~ "Exclusive Chemotherapy",
        .data$target_cohort == "niv_ipi_combination_cohort" ~ "Nivolumab+Ipilimumab",
        .data$target_cohort == "nivo_cohort" ~ "Nivolumab",
        .data$target_cohort == "pembro_cohort" ~ "Pembrolizumab",
        .default = .data$target_cohort
      )
    ) %>%
    filter(!is.na(time)) %>%
    filter(!is.na(estimate))
}

connectionDetails <- DatabaseConnector::createConnectionDetails(
  dbms = "sqlite",
  server = "./data/db.sqlite"
)
connectionHandler <- ResultModelManager::ConnectionHandler$new(connectionDetails = connectionDetails)
connectionHandler$closeConnection()

moduleList <- list(
  Abstract = Abstract$new(),
  Cohorts = list(
    Attrition = DarwinShinyModules::Table$new(read.csv("./data/cohort-attrition.csv")[-1], title = NULL, filter = "none"),
    Counts = DarwinShinyModules::Table$new(read.csv("./data/cohort-counts.csv")[-1], title = NULL, filter = "none")
  ),
  Survival = list(
    `Stage 3b 4` = CohortSurvival$new(formatData(data_3b_4), data_3b_4),
    `Stage 3b` = CohortSurvival$new(formatData(data_3b), data_3b),
    `Stage 4` = CohortSurvival$new(formatData(data_4), data_4)
  ),
  `Comparitive Effectiveness` = list(
    DarwinShinyModules::OhdsiModule$new(
      connectionHandler = connectionHandler,
      viewerFun = OhdsiShinyModules::estimationViewer,
      serverFun = OhdsiShinyModules::estimationServer
    )
  )
)

DarwinShinyModules::launchDarwinDashboardApp(moduleList, title = "P2-C3-003 - NSCLC")
