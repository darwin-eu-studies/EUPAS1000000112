
<!-- README.md is generated from README.Rmd. Please edit that file -->

# EUPAS1000000112

<!-- badges: start -->
<!-- badges: end -->

This package runs the `TreatmentPatterns` and `CohortCharacterisation`
packages to perform the characterisation; and `CohortSurvival` to
perfrom a survival analysis for the EUPAS1000000112 Non Small Cell Lung Cancer
(NSCLC) DARWIN study.

## Installation

You may install the `EUPAS1000000112` package by:

1.  Cloning the repository.
2.  Open the `EUPAS1000000112` project in Rstudio.
3.  Rebuild the R-environment from the provided lock-file in
    `./EUPAS1000000112/renv.lock` with `renv::restore()`.
4.  Build the package with `devtools::install()` or by clicking the
    *Clean and Install* button.

## Running the code

### Characterisation

1.  Follow the instructions in
    `./EUPAS1000000112/extras/codeToRun-Characterisation.R`

### Survival

1.  Follow the instructions in
    `./EUPAS1000000112/extras/codeToRun-Survival.R`

### Comparative effectiveness (CohortMethod)

1.  Follow the instructions in
    `./EUPAS1000000112/extras/codeToRun-CohortMethod.R`

## Results

### Characterisation

The results of the characterisation analysis should be a zip-file
containing the following files:

    results-DATABASE.zip
      DATABASE
        |- cohort-attrition.csv
        |- cohort-counts.csv
        |- LSC/
        |  |- all/
        |  |  |- lsc-result.csv
        |  |  |- PD-L1-classification.csv
        |  |  |- sc-result.csv
        |  |- chemotherapy/
        |     |- <same as all>
        |  |- immunotherapy
        |     |- <same as all>
        |- TP/
        |  |- stage_3b_4_2m_final/
        |  |  |- targetEventsAll/
        |  |  |  |- countsAge.csv
        |  |  |  |- countsSex.csv
        |  |  |  |- countsYear.csv
        |  |  |  |- metadata.csv
        |  |  |  |- summaryStatsTherapyDuration.csv
        |  |  |  |- treatmentCounts.csv
        |  |  |  |- treatmentDuration.csv
        |  |  |  |- treatmentPathways.csv
        |  |  |- targetEventsChemoTable/
        |  |  |- targetEventsImmunoTable/
        |  |- stage_3b_4_2m_who_ps_0/ *
        |  |  |- <same as stage_3b_4_2m_final>
        |  |- stage_3b_4_2m_who_ps_1/ *
        |  |  |- <same as stage_3b_4_2m_final>
        |  |- stage_3b_4_2m_who_ps_2/ *
        |  |  |- <same as stage_3b_4_2m_final>
        |  |- stage_3b_4_2m_who_ps_3/ *
        |     |- <same as stage_3b_4_2m_final>
        |- LSC_TNM_adjusted/
        |  |- <same as LSC>
        |- TP_TNM_adjusted/
        |  |- <same as TP>

\[\*\] An `errorLog.txt` file may show up in the
*stage_3b_4_2m_who_ps_x* folders as the cohorts depend on a certain
measurement to be present. If it is not it should include a message like
this:

    stage_3b_4_2m_who_ps_0 could not be executed with the following message: 
    Error in UseMethod("filter"): no applicable method for 'filter' applied to an object of class "NULL"

If for one reason or another the analysis fails, the files may be
incomplete and a `errorLog.txt` file should appear instead.

### Survival

The results for the survival analysis should be a zip-file containing
the following files:

    EUPAS1000000112-DATABASE-Survival.zip
      |- nsclc_3b_4/
        |- exclusive_chemo_cohort.csv
        |- niv_ipi_combination_cohort.csv
        |- nivo_cohort.csv
        |- pembro_cohort.csv
      |- nsclc_3b/
        |- exclusive_chemo_cohort.csv
        |- niv_ipi_combination_cohort.csv
        |- nivo_cohort.csv
        |- pembro_cohort.csv
      |- nsclc_3b/
        |- exclusive_chemo_cohort.csv
        |- niv_ipi_combination_cohort.csv
        |- nivo_cohort.csv
        |- pembro_cohort.csv

### Comparative effectiveness (CohortMethod)

The results should be a zip-file containing containing csv’s from the
generated `./<outputDir>/CohortMethod/sharable-results` directory.

**\[!\] The files in `./<outputDir>/CohortMethod/patient-level-files`
are PATIENT LEVEL intermediate results, and should NOT be uploaded to
the DTZ.**
