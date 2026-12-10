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

tableRMST <- function(arm, diff, desc) {
  arm |>
    dplyr::tibble() |>
    dplyr::mutate(
      cutoff_time = as.integer(.data$cutoff_time / 365.25),
      group = as.character(.data$group),
      rmst = .data$rmst / 365.25 * 12,
      variance = .data$variance / 365.25 * 12,
      std = .data$std / 365.25 * 12,
      lcl = .data$lcl / 365.25 * 12,
      ucl = .data$ucl / 365.25 * 12,
      event = .data$event / 365.25 * 12
    ) |>
    dplyr::bind_rows(
      diff |>
        dplyr::tibble() |>
        dplyr::mutate(
          cutoff_time = as.integer(.data$cutoff_time / 365.25),
          rmst_diff = .data$rmst_diff / 365.25 * 12,
          variance = .data$variance / 365.25 * 12,
          std = .data$std / 365.25 * 12,
          lcl = .data$lcl / 365.25 * 12,
          ucl = .data$ucl / 365.25 * 12,
          event = NA
        )
    ) |>
    dplyr::rename(
      `cutoff time (years)` = "cutoff_time",
      `RMST (months)` = "rmst",
      `variance (months)` = "variance",
      `std (months)` = "std",
      `lcl (months)` = "lcl",
      `ucl (months)` = "ucl",
      `event (months)` = "event",
      `RMST diff (months)` = "rmst_diff"
    ) |>
    dplyr::select(-"id") |>
    gt::gt() |>
    gt::tab_footnote(desc) |>
    gt::tab_footnote("*cutoff time is restrecited to as long follow-up time allows up to 1461 days.")
}

tableRMST(
  arm = read.csv("./inst/shiny-survival-rerun/data/RMST/nivo-rmst_per_arm.csv")[-1],
  diff = read.csv("./inst/shiny-survival-rerun/data/RMST/nivo-rmst_diff.csv")[-1],
  desc = "Target: Nivolumab; Comparator: Chemotherapy; Outcome: Death"
) |>
  gt::gtsave(filename = "./dev/rmst-nivolumab.docx")

tableRMST(
  arm = read.csv("./inst/shiny-survival-rerun/data/RMST/nivo_Ipi-rmst_per_arm.csv")[-1],
  diff = read.csv("./inst/shiny-survival-rerun/data/RMST/nivo_Ipi-rmst_diff.csv")[-1],
  desc = "Target: Nivolumab + Iplimumab; Comparator: Chemotherapy; Outcome: Death"
) |>
  gt::gtsave(filename = "./dev/rmst-nivolumab+ipilimumab.docx")

tableRMST(
  arm = read.csv("./inst/shiny-survival-rerun/data/RMST/pembro-rmst_per_arm.csv")[-1],
  diff = read.csv("./inst/shiny-survival-rerun/data/RMST/pembro-rmst_diff.csv")[-1],
  desc = "Target: Pembrolizumab; Comparator: Chemotherapy; Outcome: Death"
) |>
  gt::gtsave(filename = "./dev/rmst-pembrolizumab.docx")
