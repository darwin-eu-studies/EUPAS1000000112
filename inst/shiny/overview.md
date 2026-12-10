# DARWIN EU(R) - Overall survival in patients with advanced or metastatic non-small cell lung cancer treated with selected immunotherapies as first line of treatment

[EUPAS1000000112](https://catalogues.ema.europa.eu/node/4013/)

Over the last decade, a better understanding of the molecular mechanism of lung cancer has led to the development of new therapies resulting in improvement in overall survival, mostly driven by advances in the treatment of non-small cell lung cancer (NSCLC). NSCLC has been recognized as a set of multiple diseases; therefore, numerous approved targeted therapies are now available in driver mutation positive NSCLC, and immunotherapies in the form of immune checkpoint inhibitor(s) (ICIs) are indicated in patients without a driver mutation.  

While there is evidence on the clinical efficacy of these immunotherapies, there is still uncertainty on the benefits for a more diverse patient population treated outside clinical trials. A better understanding of the effectiveness of these medicines in real-life, which is the aim of this study, can help inform health technology assessment. This is particularly important considering the high costs of these immunotherapies, their increasing widespread use and population aging coupled with high incidence in older age groups. 


The **overall aim** of this study is to assess the overall survival of patients with advanced or metastatic NSCLC who initiate first-line treatment with selected immunotherapies (pembrolizumab, atezolizumab, cemiplimab, nivolumab and durvalumab) and how it compares to the survival of advanced or metastatic NSCLC patients treated with chemotherapies as first line. 
The **specific objectives** of this study are: 
  1) To characterise treatments received by patients with advanced or metastatic NSCLC, including treatment combinations and sequences.
2) To estimate the overall survival rates of patients with advanced or metastatic NSCLC who initiated treatment with immunotherapies (Pembrolizumab, Nivolumab, Atezolizumab, Cemiplimab, Durvalumab) and also with chemotherapies (cisplatin, carboplatin, pemetrexed, paclitaxel, docetaxel, gemcitabine, and vinorelbine) given as **monotherapy or in combination (as per the label) and as first line of treatment**, regardless of treatment discontinuation or treatment switch. 
3) To compare the overall survival of patients with advanced or metastatic NSCLC under each immunotherapy to that of chemotherapy (reference cohort) and to compare overall survival between immunotherapies. 


An interim report will be developed upon completion of the first objective to characterise treatments in the target patient population. Based on the results, the specific cohorts for objectives 2 and 3 will be established.

To address objectives 2 and 3 a target trial emulation approach will be used. The estimand of the target trial is defined as per the following attributes:

Population: Patients with advanced or metastatic NSCLC.

- Treatments:
  - Pembrolizumab
  - Nivolumab
  - Atezolizumab
  - Cemiplimab
  - Durvalumab
  - Chemotherapies (cisplatin, carboplatin, pemetrexed, paclitaxel, docetaxel, gemcitabine, and vinorelbine) given as monotherapy or in combination (as per the label) and as first line of treatment.
- Variable/outcome: overall survival, i.e. time from initiation of treatment to death from any cause.
- Summary measure: hazard rate. The hazard ratio will be used for comparison between treatment groups.
- Intercurrent events: treatment discontinuation and treatment switch. Both will be dealt with a 'treatment policy strategy', i.e. the interest lies on effectiveness of the above treatment regardless of treatment discontinuation and treatment switch.

Based on the above attributes, the estimand (precise research question of interest) targeted with objectives 2 and 3 can be described as: what is hazard ratio of time to death from any cause in selected immunotherapies given as first line of treatment compared to chemotherapies given as first line of treatment regardless of treatment discontinuation or switch?

<ins>Study design</ins>

New user matched cohort study.

<ins>Population</ins>

Patients aged 18 or above with advanced or metastatic NSCLC who initiated first-line treatment with any of the therapies listed above between 01/01/2016 and 31/12/2022. One cohort will be created for each immunotherapy treatment (target cohort) as well as a cohort of new users of chemotherapies (comparator cohort).

<ins>Data sources</ins>

1. Clinical Data Warehouse of Bordeaux University Hospital (CDWBordeaux), France
2. Institut Municipal Assistencia Sanitaria Information System (IMASIS), Spain
3. Netherlands Cancer Registry (NCR), The Netherlands

<ins>Exposures</ins>

Initiation of the following first-line treatments after diagnosis of advanced or metastatic NSCLC: pembrolizumab, nivolumab, atezolizumab, cemiplimab, durvalumab, and chemotherapy (cisplatin, carboplatin, pemetrexed, paclitaxel, docetaxel, gemcitabine, and vinorelbine). Primary outcome of interest Overall survival since start of therapy of advanced or metastatic NSCLC.

<ins>Follow-up</ins>

Participants will be followed in each cohort from therapy initiation date until date of death, loss to follow-up or end of data availability in each database.

<ins>Data analyses</ins>

All analyses will be conducted separately for each database, and will be carried out in a federated manner, allowing analyses to be run locally without sharing patient-level data.

First, we will run cohort diagnostics to evaluate data availability and data quality in terms of identification of advanced or metastatic NSCLC as well as recording of cancer treatments of interest.

A minimum cell count of 5 will be used when reporting results, with any smaller counts reported as "<5" to comply with the database's privacy protection regulations. All analyses will be reported by database, overall and stratified by age and sex when possible (minimum cell count reached).

_Objective 1: To characterise treatments received by patients (including combinations), and sequences (first line, second line, etc.)_

The number and % of patients receiving each of the pre-specified NSCLC treatment's as monotherapy/combinations will be described at index date, 1 to 30, 1 to 90, and 1 to 365 days post index date. Additionally, sunburst plots and Sankey diagrams will be used to describe treatment combinations and sequences over time. This will also be used to inform and evaluate sample size for the conduction of objectives 2 and 3. The results of this analysis will be reported in an interim report.

_Objective 2: To estimate the overall survival rates of patients who initiated treatments of interest given as monotherapy or in combination and as first line of treatment, regardless of treatment discontinuation or treatment switch._

Overall survival will be calculated for each study cohort using data on time at risk of death from any cause and the Kaplan-Meier method. Results will be reported as plots of the estimated survival curves as well as the estimated probability of survival at years 1, 3, and 5.

_Objective 3: To compare the overall survival under each immunotherapy to that of chemotherapy (reference cohort) and to compare overall survival between immunotherapies._

We will use a propensity score-matched cohort design, where target and comparator cohort participants will be matched to 1:1 based on propensity scores, and exact-matched on year of birth and calendar year of index date. Large-scale propensity scores (LSPS) will be estimated as the probability of exposure (target cohort) conditional on all covariates available in the data with a prevalence >1%, which will have been previously described in the results of cohort diagnostics as described above. LSPS will be estimated using Lasso regression. Hazard Ratios (HR) and 95% confidence intervals for overall survival will be estimated using Cox proportional hazards models comparing the target vs comparator (reference) cohorts after LSPS matching. Kaplan-Meier plots and/or cumulative incidence plots will be used to illustrate survival analyses.
