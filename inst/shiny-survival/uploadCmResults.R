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

dbFile <- "./data/db.sqlite"

if (file.exists(dbFile)) {
  file.remove(dbFile)
  message(sprintf("Removed: %s", dbFile))
} else {
  message(sprintf("`%s` does not exist.", dbFile))
}

connectionDetails <- DatabaseConnector::createConnectionDetails(
  dbms = "sqlite",
  server = dbFile
)

CohortMethod::uploadExportedResults(
  connectionDetails = connectionDetails,
  databaseSchema = "main",
  append = FALSE,
  exportFolder = "./data/CohortMethod",
  cohorts = data.frame(
    cohortId = c(101, 102, 103, 104, 1),
    cohortName = c("Pembrolizumab", "Nivolumab", "Nivolumab+Ipilimumab", "Exclusive Chemotherapy", "Death"),
    sql = "",
    json = ""
  )
)

connection <- DatabaseConnector::connect(connectionDetails)
DatabaseConnector::renderTranslateExecuteSql(
  connection = connection,
  sql = "UPDATE main.cm_diagnostics_summary SET unblind = 1;"
)
DatabaseConnector::disconnect(connection)
