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

#' zipResults
#'
#' @param outputDir (`character(1)`) Output directory.
#' @param dbName (`character(1)`) Database name.
#'
#' @return (`NULL`)
#' @export
zipResults <- function(outputDir, dbName) {
  curWd <- getwd()
  setwd(outputDir)
  on.exit(setwd(curWd))
  zipName <- sprintf("results-%s.zip", dbName)
  utils::zip(
    zipfile = zipName,
    files = list.files("./", recursive = TRUE)
  )
  message(sprintf("Result files are zipped to:\n  %s", normalizePath(file.path(getwd(), zipName))))
  return(invisible(NULL))
}
