# Asthma Risk Analysis in R

A reproducible R portfolio project that cleans a deliberately messy asthma
dataset, documents every repair decision, and compares interpretable logistic
classification models on a held-out test set.

> **Portfolio provenance:** this project began as a university group assignment.
> This edition is a separate reconstruction by Muhammad Afif Farihin focused on
> reproducible engineering, leakage-aware evaluation, data provenance, and safe
> public presentation. It does not include the original group script, report,
> student identifiers, or team artifacts.

## Why It Matters

Healthcare-style data rarely arrives analysis-ready. This repository demonstrates
how to turn malformed values, invalid category codes, missing outcomes, and class
imbalance into an auditable workflow instead of silently hiding those problems.

The project shows:

- schema validation and field-level data quality reporting;
- range- and code-aware cleaning in R;
- train-only imputation and standardization to prevent leakage;
- a stratified holdout design with a fixed random seed;
- baseline, risk-factor, and symptom-aware model comparison;
- balanced accuracy, sensitivity, specificity, ROC AUC, and calibration analysis;
- automated tests, Docker reproducibility, and CircleCI verification;
- a self-contained HTML report for non-technical review.

## Verified Results

The full Docker run regenerates the cleaned data, metrics, five publication-ready
figures, and the self-contained [HTML analysis report](outputs/report/asthma-analysis.html).
The following values came from the fixed-seed held-out test partition:

| Evidence | Result |
|---|---:|
| Raw records | 11,072 |
| Valid diagnosis records | 10,208 |
| Positive outcome rate | 79.4% |
| Risk-factor model ROC AUC | 0.975 |
| Risk-factor model balanced accuracy | 0.920 |
| Symptom-aware model ROC AUC | 0.990 |
| Symptom-aware model balanced accuracy | 0.974 |
| Automated checks | 4 of 4 passed |

![Held-out model comparison](outputs/figures/model-comparison.png)

These results are specific to a synthetic, heavily repaired course dataset. They
demonstrate the workflow and should not be interpreted as expected clinical
performance.

## Analysis Design

```mermaid
flowchart LR
    A["Course-provided raw CSV"] --> B["Schema and quality audit"]
    B --> C["Domain-aware cleaning"]
    C --> D["Stratified train/test split"]
    D --> E["Training-only preprocessing"]
    E --> F["Risk-factor logistic model"]
    E --> G["Symptom-aware logistic model"]
    F --> H["Held-out evaluation"]
    G --> H
    H --> I["Metrics, figures, HTML report"]
```

The **risk-factor model** uses demographics, lifestyle, environmental exposures,
medical history, and lung function. The **symptom-aware model** adds six reported
symptoms. Keeping both models makes the feature-timing assumption visible and
avoids presenting concurrent symptoms as unquestioned pre-diagnostic predictors.

## Quick Start

Requirement: Docker Desktop with Linux containers.

Run the automated checks:

```powershell
docker compose run --rm test
```

Build every analysis artifact and the HTML report:

```powershell
docker compose run --rm analysis
```

Open `outputs/report/asthma-analysis.html` in a browser after the run.

## Outputs

| Path | Purpose |
|---|---|
| `outputs/report/asthma-analysis.html` | Self-contained recruiter-facing report |
| `outputs/metrics/data_quality_audit.csv` | Field-level cleaning evidence |
| `outputs/metrics/model_comparison.csv` | Held-out performance metrics |
| `outputs/metrics/model_coefficients.csv` | Odds ratios and confidence intervals |
| `outputs/figures/` | Data quality, prevalence, ROC, calibration, and comparison charts |

## Repository Structure

```text
R/                  Cleaning, metrics, modeling, and visualization functions
analysis/           R Markdown report source
data/raw/           Licensed, de-identified course dataset
data/processed/     Generated clean table (not committed)
docs/               Data dictionary and methodology notes
outputs/            Generated figures, metrics, and report
scripts/            Pipeline and test entry points
tests/              Cleaning, metrics, modeling, and publication-safety checks
```

## Data and Safety

The upstream dataset was published by Rabie El Kharoua under CC BY 4.0. The
course-provided adaptation removes `PatientID` and `DoctorInCharge`, expands the
record count, and introduces quality defects. See [DATA_LICENSE.md](DATA_LICENSE.md)
for attribution and adaptation details.

This is an educational analysis of synthetic, de-identified data. It is not a
medical device, clinical decision aid, or source of patient-specific advice. The
models demonstrate analytical workflow only and must not be used for diagnosis.

## License

Code and original documentation are licensed under the MIT License. The dataset is
covered separately as described in [DATA_LICENSE.md](DATA_LICENSE.md).
