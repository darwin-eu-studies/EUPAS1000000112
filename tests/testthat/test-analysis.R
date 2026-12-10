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

suppressWarnings({
  library(EUPAS1000000112)
  library(CDMConnector)
  library(dplyr)
})

test_that("TreatmentPatterns", {
  dbPath <- "./test.duckdb"

  skip_if(!file.exists(dbPath))

  connection <- DBI::dbConnect(
    drv = duckdb::duckdb(),
    server = dbPath,
    dbdir = dbPath
  )

  cdm <- CDMConnector::cdmFromCon(
    con = connection,
    cdmSchema = "main",
    writeSchema = "main",
    cdmName = "test"
  )

  # Path to folder where to write the output files to.
  outputDir <- file.path(tempdir(), "dummy-output/")

  # Name of the cohort table
  cohortTableName <- "dummy_cohort_table"

  # Database Name
  dbName <- "DUMMY"

  cohortResults <- generateCohorts(
    cdm = cdm,
    cohortTableName = cohortTableName
  )

  suppressWarnings(
    runTreatmentPatterns(
      cdm = cohortResults$cdm,
      cohortSet = cohortResults$cohortSet,
      outputDir = outputDir,
      cohortTableName = cohortTableName,
      dbName = dbName
    )
  )

  r1 <- file.path(outputDir, "DUMMY", "TP", "stage_3b_4_2m")
  r2 <- file.path(outputDir, "DUMMY", "TP", "stage_3b_4_2m_prior_lung_cancer_allowed")
  expect_true(all(file.exists(
    file.path(r1, "countsAge.csv"),
    file.path(r1, "countsSex.csv"),
    file.path(r1, "countsYear.csv"),
    file.path(r1, "metadata.csv"),
    file.path(r1, "summaryStatsTherapyDuration.csv"),
    file.path(r1, "treatmentCounts.csv"),
    file.path(r1, "treatmentDurations.csv"),
    file.path(r1, "treatmentPathways.csv")
  )))

  expect_true(all(file.exists(
    file.path(r2, "countsAge.csv"),
    file.path(r2, "countsSex.csv"),
    file.path(r2, "countsYear.csv"),
    file.path(r2, "metadata.csv"),
    file.path(r2, "summaryStatsTherapyDuration.csv"),
    file.path(r2, "treatmentCounts.csv"),
    file.path(r2, "treatmentDurations.csv"),
    file.path(r2, "treatmentPathways.csv")
  )))

  try({
    unlink(outputDir, recursive = TRUE)
    DBI::dbDisconnect(connection)
  }, silent = TRUE)
})

test_that("Lage Scale Characterisation", {
  dbPath <- "./test.duckdb"

  skip_if(!file.exists(dbPath))

  connection <- DBI::dbConnect(
    drv = duckdb::duckdb(),
    server = dbPath,
    dbdir = dbPath
  )

  cdm <- CDMConnector::cdmFromCon(
    con = connection,
    cdmSchema = "main",
    writeSchema = "main",
    cdmName = "test"
  )

  # Path to folder where to write the output files to.
  outputDir <- file.path(tempdir(), "dummy-output/")

  # Name of the cohort table
  cohortTableName <- "dummy_cohort_table"

  # Database Name
  dbName <- "DUMMY"

  skip_if(!file.exists(dbPath))
  cohortResults <- generateCohorts(
    cdm = cdm,
    cohortTableName = cohortTableName
  )

  ids <- cohortResults$cohortSet %>%
    filter(startsWith(.data$cohort_name, "stage")) %>%
    pull(.data$cohort_definition_id)

  ## Large Scale Characterization ----
  runLSC(
    cdm = cohortResults$cdm,
    outputDir = outputDir,
    dbName = dbName,
    cohortTableName = cohortTableName,
    cohortIds = ids
  )

  expect_true(file.exists(
    file.path(outputDir, "DUMMY", "LSC", "lsc-result.csv")
  ))

  try({
    unlink(outputDir, recursive = TRUE)
    DBI::dbDisconnect(connection)
  }, silent = TRUE)
})
