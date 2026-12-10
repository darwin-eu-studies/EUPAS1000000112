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

customTidy <- function(x, ...) {
  # checks
  if (length(list(...)) > 0) {
    "This function only accepts a summarised_result object as an input." |>
      cli::cli_warn()
  }

  resultTypes <- x |>
    omopgenerics::settings() |>
    dplyr::filter(.data$result_id %in% unique(.env$x$result_id)) |>
    dplyr::pull("result_type") |>
    unique()
  if (length(resultTypes) > 1) {
    "Tidy is meant to work with a single result_type, but multiple result_types present: {.var {resultTypes}}." |>
      cli::cli_warn()
  }

  setNames <- omopgenerics:::settingsColumns(x)

  x <- x |>
    omopgenerics:::addSettings(settingsColumn = setNames) |>
    omopgenerics:::splitAll() |>
    omopgenerics:::pivotEstimates()

  return(x)
}
