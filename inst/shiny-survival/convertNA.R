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

paths <- list.files("./data/survival/", recursive = TRUE, full.names = TRUE)

for (path in paths) {
  path %>%
    read.csv() %>%
    dplyr::mutate(
      strata_level = dplyr::case_when(
        is.na(.data$strata_level) ~ "Missing",
        .default = .data$strata_level
      )
    ) %>%
    write.csv(file = path, row.names = FALSE)
  message(sprintf("Updated: %s", path))
}
