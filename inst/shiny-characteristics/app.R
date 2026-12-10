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

source("./global.R")

moduleList <- list(
  Abstract = Abstract$new(),

  Cohorts = list(
    counts = Counts$new(
      c(
        "./data/CDWBordeaux/cohort-counts.csv",
        "./data/NCR/cohort-counts.csv",
        "./data/IMASIS/cohort-counts.csv"
      )
    ),
    Attrition = Attrition$new(
      c(
        "./data/CDWBordeaux",
        "./data/NCR",
        "./data/IMASIS"
      )
    )
  ),

  Characteristics = list(
    All_Therapies_sc = SC$new(
      c(
        "./data/CDWBordeaux/LSC_TNM_adjusted/all/sc-result.csv",
        "./data/NCR/LSC_TNM_adjusted/all/sc-result.csv",
        "./data/IMASIS/LSC_TNM_adjusted/all/sc-result.csv"
      )
    ),
    Chemotherapies_sc = SC$new(
      c(
        "./data/CDWBordeaux/LSC_TNM_adjusted/chemotherapy/sc-result.csv",
        "./data/NCR/LSC_TNM_adjusted/chemotherapy/sc-result.csv",
        "./data/IMASIS/LSC_TNM_adjusted/chemotherapy/sc-result.csv"
      )
    ),
    Immunotherapies_sc = SC$new(
      c(
        "./data/CDWBordeaux/LSC_TNM_adjusted/immunotherapy/sc-result.csv",
        "./data/NCR/LSC_TNM_adjusted/immunotherapy/sc-result.csv",
        "./data/IMASIS/LSC_TNM_adjusted/immunotherapy/sc-result.csv"
      )
    ),

    PDL_1 = PDL1$new(
      files = c(
        "./data/NCR/LSC_TNM_adjusted/all/PD-L1-classification.csv",
        "./data/NCR/LSC_TNM_adjusted/chemotherapy/PD-L1-classification.csv",
        "./data/NCR/LSC_TNM_adjusted/immunotherapy/PD-L1-classification.csv"
      )
    )
  ),

  Large_Scale_Characterisation = list(
    All_Therapies_lsc = LSC$new(
      c(
        "./data/CDWBordeaux/LSC_TNM_adjusted/all/lsc-result.csv",
        "./data/NCR/LSC_TNM_adjusted/all/lsc-result.csv",
        "./data/IMASIS/LSC_TNM_adjusted/all/lsc-result.csv"
      )
    ),
    Chemotherapies_lsc = LSC$new(
      c(
        "./data/CDWBordeaux/LSC_TNM_adjusted/chemotherapy/lsc-result.csv",
        "./data/NCR/LSC_TNM_adjusted/chemotherapy/lsc-result.csv",
        "./data/IMASIS/LSC_TNM_adjusted/chemotherapy/lsc-result.csv"
      )
    ),
    Immunotherapies_lsc = LSC$new(
      c(
        "./data/CDWBordeaux/LSC_TNM_adjusted/immunotherapy/lsc-result.csv",
        "./data/NCR/LSC_TNM_adjusted/immunotherapy/lsc-result.csv",
        "./data/IMASIS/LSC_TNM_adjusted/immunotherapy/lsc-result.csv"
      )
    )
  ),

  Treatment_Patterns = TP$new(
    c(
      "./data/CDWBordeaux/TP_TNM/stage 3b+4/all/treatmentPathways.csv",
      "./data/NCR/TP_TNM/stage 3b+4/all/treatmentPathways.csv",
      "./data/NCR/TP_TNM/stage 3b+4 ps 0/all/treatmentPathways.csv",
      "./data/NCR/TP_TNM/stage 3b+4 ps 1/all/treatmentPathways.csv",
      "./data/NCR/TP_TNM/stage 3b+4 ps 2/all/treatmentPathways.csv",
      "./data/NCR/TP_TNM/stage 3b+4 ps 3/all/treatmentPathways.csv",
      "./data/IMASIS/TP_TNM/stage 3b+4/all/treatmentPathways.csv"
    )
  )
)

DarwinShinyModules::launchDarwinDashboardApp(appStructure = moduleList, title = "NSCLC")
