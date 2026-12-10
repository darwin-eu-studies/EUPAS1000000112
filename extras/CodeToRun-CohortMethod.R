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
library(DatabaseConnector)

# [*] EDIT BELOW ==============================================================
user <- ""
password <- ""

# Connection to database.
# See: https://darwin-eu.github.io/CDMConnector/articles/a04_DBI_connection_examples.html
connection <- DBI::dbConnect(
  drv = RPostgres::Postgres(),
  dbname = "",
  host = "",
  user = user,
  password = password
)

writeSchema <- ""
cdmSchema <- ""

cdm <- CDMConnector::cdmFromCon(
  con = connection,
  cdmSchema = cdmSchema,
  writeSchema = writeSchema
)

# Connection Details
connectionDetails <- DatabaseConnector::createConnectionDetails(
  dbms = "postgresql",
  user = user,
  password = password,
  server = "",
  port = "",
  extraSettings = "",
  connectionString = "",
  pathToDriver = ""
)

# Path to folder where to write the output files to.
outputDir <- ""

# Name of the cohort table
cohortTableName <- ""

# Database Name
dbName <- ""

# Mutli Threading Settings
multiThreadingSettings <- CohortMethod::createDefaultMultiThreadingSettings(
  maxCores = 4
)

# [!] DO NOT EDIT BELOW =======================================================
## Generate Cohorts ----
cohortResults <- generateCohorts(
  cdm = cdm,
  cohortTableName = cohortTableName,
  outputDir = outputDir,
  dbName = dbName
)

saveRDS(cohortResults$cohortSet, file.path(outputDir, "cohortSet.rds"))

## Stage 3b 4 ----
cohortResults <- list(
  cohortSet = cohortSet,
  cdm = cdm
)

cdm <- makeCMCohorts(
  cdm = cohortResults$cdm,
  cohortSet = cohortResults$cohortSet,
  nsclcCohort = "nsclc_3b_4"
)

## CohortMethod ----
runCohortMethod(
  dbName = dbName,
  connectionDetails = connectionDetails,
  cdmDatabaseSchema = cdmSchema,
  resultsSchema = writeSchema,
  outputDir = file.path(outputDir, "nsclc_3b_4"),
  multiThreadingSettings = multiThreadingSettings
)
