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

# Install Renv
# Specific version according to the renv.lock file
remotes::install_version(package = "renv", version = "1.0.7")

# Activate renv, if not already activated.
renv::activate()

# Restore the packages.
renv::restore()

# Build the Diagnostics package
devtools::install()

# Libraries
library(EUPAS1000000112)
library(CDMConnector)
library(dplyr)

# [*] EDIT BELOW ==============================================================
# Connection to database.
# See: https://darwin-eu.github.io/CDMConnector/articles/a04_DBI_connection_examples.html
connection <- DBI::dbConnect(
  drv = RPostgres::Postgres(),
  dbname = "",
  host = "",
  user = "",
  password = ""
)

cdm <- CDMConnector::cdmFromCon(
  con = connection,
  cdmSchema = "",
  writeSchema = ""
)

# Path to folder where to write the output files to.
outputDir <- ""

# Name of the cohort table
cohortTableName <- ""

# Database Name
dbName <- ""

# [!] DO NOT EDIT BELOW =======================================================
## Generate Cohorts ----
cohortResults <- generateCohorts(
  cdm = cdm,
  cohortTableName = cohortTableName,
  outputDir = outputDir,
  dbName = dbName
)

## TreatmentPatterns ----
runTreatmentPatterns(
  cdm = cohortResults$cdm,
  cohortSet = cohortResults$cohortSet,
  outputDir = outputDir,
  dbName = dbName,
  TNMAdjustment = TRUE
)

runTreatmentPatterns(
  cdm = cohortResults$cdm,
  cohortSet = cohortResults$cohortSet,
  outputDir = outputDir,
  dbName = dbName,
  cohortTableName = cohortTableName,
  TNMAdjustment = FALSE
)

## Large Scale Characterization ----
runLSC(
  cdm = cohortResults$cdm,
  outputDir = outputDir,
  dbName = dbName,
  TNMAdjustment = TRUE
)

runLSC(
  cdm = cohortResults$cdm,
  outputDir = outputDir,
  dbName = dbName,
  TNMAdjustment = FALSE
)

## Zip up results
zipResults(outputDir = outputDir, dbName = dbName)
