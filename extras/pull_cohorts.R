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

library(ROhdsiWebApi)
library(dplyr)

baseUrl <- ""

# this token was copied from the browser
token <- ""

setAuthHeader(baseUrl, authHeader = token)

# Cohorts per DB
# Database  NSCLC           Treatment
# IMASIS    845             817-829
# NCR       845-843, 845    817-829
# Bordeaux  845             817-829

cohortIds <- c(
  # Treatments
  # c(817:829),
  # NSCLC
  # c(840:843), 845
  # 889, 891
  1220, 1221
)

for (id in cohortIds) {
  ROhdsiWebApi::insertCohortDefinitionInPackage(
    baseUrl = baseUrl,
    cohortId = id,
    jsonFolder = "./inst/cohorts/",
    sqlFolder = tempdir()
  )
}
