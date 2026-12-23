# Data

## `extraction/`: data extraction forms

The files hold the values extracted from the published reports of 9 trials: the 5 trials of the main analysis set (ILLUMINATE, dal-OUTCOMES, dal-GenE, ACCELERATE, REVEAL) and the 4 trials that sensitivity set S1 adds (DEFINE, REALIZE, BROADWAY, BROOKLYN; their primary objective was lipid modification). One row is one cell of a form: one field of one item in one trial. There are 2,715 cells.

| File | Rows | Content |
|---|---|---|
| `form_A_trial_characteristics.csv` | 81 | Form A: drug, dose, background statin, participants in each group, median follow-up, early termination and definition of the primary end point |
| `form_B_outcomes.csv` | 1,279 | Form B: for each cardiovascular outcome, the estimate with its confidence limits, events and participants in each group, follow-up, and how the report defines the outcome |
| `form_C_lipids.csv` | 518 | Form C: LDL-C, HDL-C, non-HDL-C, apoB and Lp(a) by time point: value in each group, differences, statistic and unit |
| `form_D_safety.csv` | 837 | Form D: for each safety outcome, events and participants in each group or means and standard deviations, the estimate where one is printed, and how the report defines the outcome |
| `derived_quantities.csv` | 322 | Quantities computed from the forms (standard errors of log estimates, event proportions, conversions to mmol/L, differences), each with its formula and inputs |
| `sources.csv` | 21 | The report files named in the forms: trial, PubMed identifier, kind of document and number of cells read in it |
| `columns.csv` | 18 | The column dictionary printed below |
| `extraction_forms.xlsx` | | The same tables in one workbook (sheets `A_trial`, `B_outcomes`, `C_lipids`, `D_safety`, `derived`, `sources`, with the dictionary in `columns`) |

Items of form B: MACE as defined by each trial (primary composite), harmonised 3-point MACE (cardiovascular death, myocardial infarction, stroke), all-cause death, cardiovascular death, coronary heart disease death, myocardial infarction, ischaemic stroke, coronary revascularisation, hospitalisation for unstable angina, and the adjudicated cardiovascular events of the lipid-modification trials. Items of form D: serious infection, cancer, new-onset diabetes, hepatic adverse events, renal adverse events, non-cardiovascular death, discontinuation due to adverse events and change in systolic blood pressure. The names of the items are spelled as in the forms.

How the 2 extractions of each cell were made, compared and reconciled is described in the Supplement of the article.

## Columns of the forms

| Column | Meaning |
|---|---|
| `trial` | Trial acronym. |
| `form` | A, trial characteristics; B, outcomes; C, lipids; D, safety. |
| `item` | Row of the form. Form A: `TRIAL`. Form B and form D: the outcome. Form C: the lipid and its time point in months (for example `LDL-C\|TP:12.0`; `TP:NR` when the time point is not reported). |
| `field` | Quantity extracted for that row (for example `HR`, `lo`, `hi`, `events_cetp`, `n_control`). Fields that begin with `ROW.` describe the row itself (estimate type, event unit, population, time horizon, components). `cetp` is the CETP-inhibitor group and `control` the comparison group. |
| `status` | `VALUE`: a number or phrase printed in the report. `NR`: not reported in the documents read (a real value, never 0). `FIGURE_ONLY`: given only inside a figure. `UNRESOLVED`: the reports do not settle it (value left empty). |
| `value` | The reconciled value: the number or phrase as printed in the report or, in the coded fields (those that begin with `ROW.`, and `statistic`, `estimate_type`, `hr_location` and `early_termination_YN`), a code of the form. A text of more than 15 words is not reproduced: it is given in condensed form and begins with `[condensed]`. |
| `extraction_1_status`, `extraction_1_value` | First of the 2 extractions of the cell. Empty when that extraction had no such cell. `AMBIGUOUS`: the extraction did not settle on one value. A text of more than 15 words is given as in column `value` when it was the same text, and as `[text not reproduced]` when it was not. |
| `extraction_2_status`, `extraction_2_value` | Second of the 2 extractions of the cell; same conventions. |
| `extractions_identical` | `TRUE` when the 2 extractions had the same status and the same value, character for character, in their original wording; `FALSE` otherwise (including cells present in one extraction only and text fields worded differently). |
| `source_document` | File of the report the value was read in; `sources.csv` gives the trial, the PubMed identifier and the kind of document. |
| `pdf_page`, `printed_page` | Page of that file, and page number printed in the report. |
| `table_or_figure` | Table, figure or section of the report. |
| `row_label_as_printed`, `column_header_as_printed` | Labels of the table row and column where the value was read. |

Columns of `derived_quantities.csv`: `trial`, `form`, `item`, then `quantity` (what was computed), `derived_value`, `rule` (the formula) and `inputs` (the values of the forms that entered it).

## The cells in numbers

| | Cells |
|---|---|
| `VALUE` | 1,470 |
| `NR` | 1,211 |
| `FIGURE_ONLY` | 30 |
| `UNRESOLVED` | 4 |
| The 2 extractions identical | 2,453 |
| The 2 extractions not identical | 262, of which 119 are cells present in one extraction only |
| Text given in condensed form | 26 |

The 4 unresolved cells are the definition and the 2 event counts of cancer in dal-GenE, and the number of participants of the CETP-inhibitor group for myocardial infarction in REALIZE.

## Check of the places cited

The forms were compared with the text layer of the report files. Each of the 748 values that are plain numbers is found on the page cited, and so is each of the 1,293 row labels (for the supplement of the pooled analysis, a text document without fixed pages, in the document cited). Of the 1,408 column headers, 1,286 are found as one string on the page cited; the others include headers printed on 2 lines and headers of tables that continue from an earlier page. Of the 2,002 table or figure names, 1,960 are found on the page cited; of the other 42, 41 are on later pages of a table that starts on an earlier page.

The published correction of the BROOKLYN report (Nat Med. 2026;32:1935) changes 2 confidence limits of the triglyceride results given in the text; the forms do not hold triglycerides.

## How the analyses use the forms

The analyses read their own input files, in [`analysis/<step>/inputs/`](../analysis/README.md). They take their values from these forms, with the following additions.

1. Values given only inside a figure (`FIGURE_ONLY`) that an analysis needs were read from that figure: all-cause death, cardiovascular death, non-cardiovascular death and cancer in REVEAL (Figures S3 and S4 of its Supplementary Appendix), and discontinuation due to adverse events in ILLUMINATE (Figure 1 of its report).
2. The LDL cholesterol values of dal-OUTCOMES at 12 months, which its report gives only in Figure 1, were digitized from that figure for the meta-regression.
3. For BROADWAY and BROOKLYN, MACE comes from the item `S1 adjudicated cardiovascular events (SAP 2.2 source)`, that is, from the per-trial estimates of the pooled analysis of the sponsor (J Am Coll Cardiol. 2025;86:1046-1056), as section 2.2 of the registered statistical analysis plan specifies, and not from the item of the trial-defined composite.
4. The post hoc sensitivity analyses added values read in the reports that are not cells of the forms, among them stroke of any type in ACCELERATE and neoplasm adverse events in dal-GenE. The Supplement of the article gives them.
5. The step `AT20_added_outcomes` (post hoc) uses cells of the forms that no other step uses, and these values that are not cells of the forms: the composite of ILLUMINATE built on coronary instead of cardiovascular death; the events of new-onset diabetes in ILLUMINATE, dal-OUTCOMES, ACCELERATE and REVEAL, from secondary reports (Circulation. 2011;124:555-562; Diabetes Care. 2020;43:1077-1084; BMJ Open Diabetes Res Care. 2020;8:e000943), which the forms do not cover; the difference in systolic blood pressure of REVEAL with its standard error (Table S6 of its Supplementary Appendix 1; the form has the rounded difference given in the article); and the deaths of BROOKLYN, which its report gives only as adverse events leading to death (`NR` for all-cause death in the form).

## Limits

The reconciled forms were checked by a blinded re-extraction of the adjudicated rows and of a random sample; a stratum with more than 5% of discrepant cells was extracted again, at most twice. Three strata stayed above 5%: the lipids of dal-OUTCOMES, the lipids of DEFINE and the outcomes of REALIZE. Their values that enter an analysis were checked directly against the reports.

## Licence

These files are released under the Creative Commons Attribution 4.0 International License; see [`LICENSE-DATA.md`](../LICENSE-DATA.md).
