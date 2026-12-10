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

#' makeCMCohorts
#'
#' @param cdm (`cdm_reference`) CDM object
#' @param cohortSet (`data.frame`) Cohorts et
#'
#' @returns `cdm_reference`
#' @export
makeCMCohorts <- function(cdm, cohortSet, nsclcCohort) {
  cdm <- makeSurvivalCohorts(
    cdm = cdm,
    cohortSet = cohortSet,
    nsclcCohort = nsclcCohort
  )

  cdm <- CohortSurvival::generateDeathCohortSet(
    cdm = cdm,
    name = "nsclc_death",
    cohortId = 1
  )

  cdm$cm_cohort_table <- dplyr::union_all(
    dplyr::union_all(
      dplyr::union_all(
        dplyr::union_all(
          cdm$exclusive_chemo_cohort,
          cdm$niv_ipi_combination_cohort
        ),
        cdm$nivo_cohort
      ),
      cdm$pembro_cohort,
    ),
  cdm$nsclc_death
  ) %>%
    dplyr::compute(name = "cm_cohort_table", temporary = FALSE)
  return(cdm)
}

#' runCohortMethod
#'
#' @param connectionDetails (`ConnectionDetails`) connectionDetails from DatabaseConnector.
#' @param cdmDatabaseSchema (`character(1)`) Schema of the CDM.
#' @param resultsSchema (`character(1)`) Result schema (same schema used for CDMConnector)
#' @param multiThreadingSettings (`MultiThreddingSettings`) Multithreading settings.
#' @param outputDir (`character`) Output folder.
#'
#' @export
#'
#' @returns `referenceTable`
runCohortMethod <- function(dbName, connectionDetails, cdmDatabaseSchema, resultsSchema, outputDir, multiThreadingSettings) {
  outputFolder <- file.path(outputDir, "CohortMethod", "patient-level-files")
  exportFolder <- file.path(outputDir, "CohortMethod", "sharable-results")
  dir.create(exportFolder, recursive = TRUE, showWarnings = FALSE)

  covarSettings <- FeatureExtraction::createCovariateSettings(
    useDemographicsGender = TRUE,
    useDemographicsAge = TRUE,
    useDemographicsAgeGroup = TRUE,
    useDemographicsIndexYear = TRUE,
    useMeasurementLongTerm = TRUE,
    useMeasurementMediumTerm = TRUE,
    useMeasurementShortTerm = TRUE,
    useConditionEraLongTerm = TRUE,
    useConditionEraMediumTerm = TRUE,
    useConditionEraShortTerm = TRUE,
    useConditionOccurrenceLongTerm = TRUE,
    useConditionOccurrenceMediumTerm = TRUE,
    useConditionOccurrenceShortTerm = TRUE,
    includedCovariateConceptIds = c(
      # Gender
      8507,
      8532,

      # Stage 3B and above
      1634175, 1633431, 1634556, 1634626, 1634150, 1634411, 1634918, 1633961,
      1633718, 1635372, 1634789, 1634297, 1635253, 1633418, 1634571, 1635764,
      1633773, 1634220, 1635437, 1635126, 1634395, 1634759, 1635045, 1633393,
      1633736, 1634612, 1635533, 1635395, 1635859, 1634811, 1634006, 1635435,
      1635086, 1634543, 1633957, 1634911, 1633536, 1635054, 1635770, 1634299,
      1635602, 1634694, 1635014, 1634333, 1635761, 1634348, 1635330, 1634849,
      1633614, 1635272, 1635238, 1634135, 1635485, 1634218, 1635440, 1633759,
      1635031, 1633639, 1635642, 1635214, 1635728,

      # Stage 4
      1633675, 1633748, 1635066, 1635355, 1633439, 1633308, 1635567, 1633577,
      1634063, 1635365, 1635232, 1634688, 1635404, 1634525, 1634350, 1634384,
      1635450, 1634447, 1633316, 1635518, 1633924, 1634295, 1635314, 1634131,
      1634551, 1634487, 1633298, 1633786, 1634005, 1633697, 1635006, 1635708,
      1633370, 1634285, 1634810, 1635029, 1634250, 1635337, 1635273, 1633929,
      1635234, 1633902, 1634492, 1634472, 1633372, 1634537, 1635745, 1635230,
      1634614, 1635757, 1633272, 1634875, 1634451, 1634766, 1634377, 1634488,
      1635833, 1635208, 1635806, 1635323, 1635893, 1635370, 1635053, 1635787,
      1634731, 1634208, 1633270, 1633922, 1634480, 1634152, 1635535, 1634307,

      # ECOG (WHO Performance Status Grade) (0 - 4)
      4190931,
      4161577,
      4161578,
      4162590,
      4161579
    ),
    addDescendantsToInclude = TRUE,
    excludedCovariateConceptIds = c(
      45892628, # Nivolumab
      40238188, # Ipilumab
      45775965, # Pembrolizumab

      # Chemotherapies
      1343346, # vinorelbine
      1304919, # pemetrexed
      1378382, # paclitaxel
      1314924, # gemcitabine
      1315942, # docetaxel
      1397599, # cisplatin
      1344905  # carboplatin
    ),
    addDescendantsToExclude = TRUE
  )

  # Pembrolizumab, Nivolumab, Nivolumab+Ipilumab
  t <- c(101, 102, 103)
  # Any Chemotherapy
  c <- c(104)
  # Death
  o <- c(1)

  targetComparatorOutcomesList <- lapply(t, function(targetId) {
    CohortMethod::createTargetComparatorOutcomes(
      targetId = targetId,
      comparatorId = c,
      outcomes = list(
        CohortMethod::createOutcome(
          outcomeId = o,
          outcomeOfInterest = TRUE,
          trueEffectSize = NA
        )
      )
    )
  })

  getDbCmDataArgs <- CohortMethod::createGetDbCohortMethodDataArgs(
    studyStartDate = "",
    studyEndDate = "",
    firstExposureOnly = TRUE,
    removeDuplicateSubjects = "keep first",
    restrictToCommonPeriod = FALSE,
    washoutPeriod = 0,
    maxCohortSize = 0,
    covariateSettings = covarSettings
  )

  createStudyPopArgs <- CohortMethod::createCreateStudyPopulationArgs(
    firstExposureOnly = TRUE,
    restrictToCommonPeriod = TRUE,
    washoutPeriod = 0,
    removeDuplicateSubjects = "keep first",
    removeSubjectsWithPriorOutcome = TRUE,
    minDaysAtRisk = 0,
    riskWindowStart = 0,
    startAnchor = "cohort start",
    riskWindowEnd = 0,
    endAnchor = "cohort end"
  )

  fitOutcomeModelArgs <- CohortMethod::createFitOutcomeModelArgs(
    modelType = "cox"
  )

  createPsArgs <- CohortMethod::createCreatePsArgs()
  matchOnPsArgs <- CohortMethod::createMatchOnPsArgs(
    caliper = 0.2,
    maxRatio = 1
  )

  psAnalysis <- CohortMethod::createCmAnalysis(
    analysisId = 1,
    description = "Propensity Score Matching",
    getDbCohortMethodDataArgs = getDbCmDataArgs,
    createStudyPopArgs = createStudyPopArgs,
    createPsArgs = createPsArgs,
    trimByPsArgs = NULL,
    trimByPsToEquipoiseArgs = NULL,
    trimByIptwArgs = NULL,
    truncateIptwArgs = NULL,
    matchOnPsArgs = matchOnPsArgs,
    matchOnPsAndCovariatesArgs = NULL,
    stratifyByPsArgs = NULL,
    stratifyByPsAndCovariatesArgs = NULL,
    computeSharedCovariateBalanceArgs = CohortMethod::createComputeCovariateBalanceArgs(),
    computeCovariateBalanceArgs = CohortMethod::createComputeCovariateBalanceArgs(),
    fitOutcomeModelArgs = fitOutcomeModelArgs
  )

  fitOutcomeModelArgs_mod <- CohortMethod::createFitOutcomeModelArgs(
    modelType = "cox",
    useCovariates = TRUE
  )

  modAnalysis <- CohortMethod::createCmAnalysis(
    analysisId = 2,
    description = "Covariates In Model",
    getDbCohortMethodDataArgs = getDbCmDataArgs,
    createStudyPopArgs = createStudyPopArgs,
    createPsArgs = NULL,
    trimByPsArgs = NULL,
    trimByPsToEquipoiseArgs = NULL,
    trimByIptwArgs = NULL,
    truncateIptwArgs = NULL,
    matchOnPsArgs = NULL,
    matchOnPsAndCovariatesArgs = NULL,
    stratifyByPsArgs = NULL,
    stratifyByPsAndCovariatesArgs = NULL,
    computeSharedCovariateBalanceArgs = CohortMethod::createComputeCovariateBalanceArgs(),
    computeCovariateBalanceArgs = CohortMethod::createComputeCovariateBalanceArgs(),
    fitOutcomeModelArgs = fitOutcomeModelArgs_mod
  )

  analysisList <- list(
    psAnalysis,
    modAnalysis
  )

  referenceTable <- CohortMethod::runCmAnalyses(
    connectionDetails = connectionDetails,
    cdmDatabaseSchema = cdmDatabaseSchema,
    exposureDatabaseSchema = resultsSchema,
    exposureTable = "cm_cohort_table",
    outcomeDatabaseSchema = resultsSchema,
    outcomeTable = "cm_cohort_table",
    outputFolder = outputFolder,
    cmAnalysisList = analysisList,
    targetComparatorOutcomesList = targetComparatorOutcomesList,
    refitPsForEveryOutcome = FALSE,
    refitPsForEveryStudyPopulation = TRUE,
    multiThreadingSettings = multiThreadingSettings
  )

  CohortMethod::exportToCsv(
    outputFolder = outputFolder,
    exportFolder = exportFolder,
    databaseId = dbName,
    minCellCount = 5
  )

  return(referenceTable)
}
