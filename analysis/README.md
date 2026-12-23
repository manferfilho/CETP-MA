# Analysis

Each folder is one step of the analysis: a Quarto file with the R code, its `inputs/` and the tables it writes (`R_OUT/`); the 4 steps that draw also write `FIGURES/` when they are run. The codes at the start of the names (AT7, AT8, ...) are the codes of the steps; every file a step reads or writes carries its code. `run_all.R`, in the folder above, runs the steps in the order of this table.

| Step | Content | Files of other steps that it reads |
|---|---|---|
| `AT7_pairwise` | Pairwise random-effects synthesis of MACE and all-cause death in the analysis sets; count-based information size | |
| `AT8_sensitivity_bayes` | Sensitivity estimators, count-based risk ratio synthesis, Bayesian synthesis | |
| `AT9_trial_sequential` | Trial sequential analysis of MACE | |
| `AT4S_set_S5` | Sensitivity set S5 (ILLUSTRATE and dal-PLAQUE added), count-based risk ratio | input of AT8 |
| `AT11_metaregression` | Meta-regression on achieved LDL-C, apoB and non-HDL-C, with the frozen prediction interval | |
| `AT14_secondary_safety` | Secondary and safety outcomes, main set | |
| `AT15_covariates` | Trial-level covariate meta-regressions; dalcetrapib model | |
| `AT16_reconstructed_data` | Individual patient data reconstructed from the published Kaplan-Meier curves; landmark and RMST analyses; 2 figures | |
| `AT19_robustness` | Post hoc robustness and completeness sensitivity analyses | table and input of AT16 |
| `AT20_added_outcomes` | Post hoc analyses of outcomes and trial data that the other steps do not use: 3-point MACE, new-onset diabetes, change in systolic blood pressure, all-cause death in sensitivity set S1 with BROOKLYN | |
| `AT18_s1_counts_central` | Count-based MACE in sensitivity set S1 with the REALIZE composite; central illustration | tables of AT7, AT8, AT9, AT11, AT16 |
| `AT12_figures` | Forest plots, meta-regression figure, trial sequential analysis figure, PRISMA flow diagram; exploratory HDL-C model | inputs of AT8 and AT11, table of AT9 |
| `AT17_figures` | Forest plot of sensitivity set S2, secondary outcomes, Bayesian posteriors | inputs of AT8 and AT14 |

`common/HOUSE_FUNCTIONS_v02.R` holds the functions shared by the 4 steps that draw figures (export of each figure as TIFF, PNG and PDF, and the guards).

## Inputs

The `inputs/` files hold the trial-level values that each step reads; they come from the data extraction forms in [`data/extraction/`](../data/README.md), with the additions listed there. `AT7_pairwise/inputs/AT7_PAIRWISE_INPUT_v03.csv` and `AT8_sensitivity_bayes/inputs/AT8_INPUT_v03.csv` are the same file under 2 names. `AT11_metaregression/inputs/AT11_COVARIATES_RAW_v01.csv` and `AT12_figures/inputs/AT12_HDL_RAW_v01.csv` give the report, page and table or figure of each lipid value; no step reads them. `AT16_reconstructed_data/inputs/AT16_KM_POINTS_v02.csv` holds the points read from the published Kaplan-Meier curves, and `AT16_NAR_v01.csv` the numbers at risk reported with them. In the 3 files of `AT20_added_outcomes/inputs/`, each value stands beside the report, page and table in which it was read; the 7 rows of block `S1` repeat values of `AT8_INPUT_v03.csv`.

## What the code checks

- **Guard (a), inputs.** The sha256 of every input file is compared with the value stored in the code, together with hardcoded counts (trials, participants, events). A file that differs stops the step.
- **Guard (b), figures.** No drawn text may leave the figure; each exported PNG is read back and its border checked.
- **Guard (c), reproduction.** Every result is compared with reproduction targets hardcoded in the code (values of earlier runs and of an independent implementation that is not part of this repository). A value outside its tolerance stops the step.

A guard that stops a step writes a diagnostic file to `R_OUT/` or `RENDER_LOGS/` of that step.

## Outputs

The `R_OUT/` folders hold the tables (CSV), a manifest with the sha256 of each table, and the session information of the runs of 22 December 2026 (R 4.5.2); the 4 steps that draw keep their session information beside their Quarto file. Files named `*_REPRO*` list every value compared by guard (c) with its target. The figures (`FIGURES/`, as TIFF, PNG and PDF), the HTML reports and the render logs are written when the code is run and are not stored in this repository.
