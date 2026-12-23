# CETP inhibition and major adverse cardiovascular events

Data and code for the systematic review

> **Cholesteryl Ester Transfer Protein Inhibition and Major Adverse Cardiovascular Events: A Preregistered Systematic Review and Meta-Analysis Frozen Before the PREVAIL Trial**

The protocol is registered in PROSPERO (CRD420261498000). The reference of the article will be added here when it is published.

## What is here

| Path | Content |
|---|---|
| `data/extraction/` | The data extraction forms of the 9 trials: trial characteristics, outcomes, lipids and safety. One row per extracted cell (2,715 cells), with the 2 extractions of the cell, the reconciled value and the place in the report where it was read. The files and their columns are described in [`data/README.md`](data/README.md). |
| `analysis/` | R code (Quarto) of the statistical analyses and of the figures, one folder per step, each with its input files (`inputs/`) and the tables it writes (`R_OUT/`). The steps are described in [`analysis/README.md`](analysis/README.md). |
| `run_all.R` | Runs every step in the order needed. |

Not in this repository: the figure files, the HTML reports and the render logs, which the code writes when it is run; the risk-of-bias and GRADE working tables. The full texts of the trial reports and the files exported from the bibliographic databases are not redistributed.

The code is the code used for the article. For this repository the file paths and the names of files and folders were changed to this layout, and internal working notes were removed from titles, comments and labels. The tables in `R_OUT/` come from runs of this repository's code on 22 December 2026. Of the 53 tables, 51 are identical, byte for byte, to the tables of the analysis runs behind the article; `AT8_R_BAYES_v03.csv` differs in one text label, and `AT20_REPRO_COMPARISON_v01.csv` is written only by the code of this repository.

## How to run

1. Install R, Quarto and the R packages `metafor`, `bayesmeta`, `RTSA`, `survival`, `survRM2`, `IPDfromKM`, `digest`, `png`, `dplyr`, `knitr`, `rmarkdown` and `quarto`.
2. Open `CETP-MA.Rproj` in RStudio, or start R in the folder that holds `run_all.R`.
3. Run `source("run_all.R", encoding = "UTF-8")`.

The runs of 22 December 2026 took 21 minutes in all, of which the Bayesian step took 11.5. Each step writes its tables to `analysis/<step>/R_OUT/`, its figures (4 steps) to `analysis/<step>/FIGURES/` as TIFF, PNG and PDF, and an HTML report beside its Quarto file. The input files are read and never changed. A step that fails does not stop the others; the summary at the end lists each result.

Those runs used R 4.5.2 on Windows 11 with metafor 5.0-1, bayesmeta 3.5, RTSA 0.2.2, survival 3.8-3, survRM2 1.0-4, IPDfromKM 0.1.10, digest 0.6.39 and png 0.1-9. Each step records its own session information (`SESSION_INFO_*.txt`).

### What the code checks before it reports anything

Every step compares the sha256 of its input files with the values stored in the code, and every result with reproduction targets hardcoded in the code; a difference stops the step. Details are in [`analysis/README.md`](analysis/README.md). Two consequences:

- Git must not convert line endings, or the input files no longer match their sha256. The file `.gitattributes` of this repository sets that.
- With other versions of R or of the packages, a result can differ in its last digits by more than the tolerance of a guard. The step then stops and writes the differences to a diagnostic file.

## Authors

The contributions of each author are given in the article and its Supplement.

## Licence

The code is released under the MIT License ([`LICENSE`](LICENSE)). The files in `data/`, and the input files and tables in `analysis/` (`inputs/` and `R_OUT/`), are released under the Creative Commons Attribution 4.0 International License ([`LICENSE-DATA.md`](LICENSE-DATA.md)).

## Questions

Please open an issue in this repository.
