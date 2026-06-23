# Methodology

## Cleaning Policy

The raw file is immutable input. The pipeline reads every column as text so that
malformed values are visible before type conversion.

- Empty cells and literal `NA` values become missing.
- Underscores embedded in continuous measurements are removed before numeric
  parsing because the course data uses them as injected formatting defects.
- Documented numeric ranges and category code sets are enforced field by field.
- Invalid values become missing; they are never silently clipped to a boundary.
- Exact duplicate rows are removed and counted.
- Missing outcomes are never imputed.

## Evaluation Policy

Valid-outcome records are stratified into 75% training and 25% test partitions.
All imputation values, factor levels, centers, scales, and decision thresholds are
estimated from training data only.

Continuous predictors use median imputation and standardization. Categorical
predictors use mode imputation. A missingness indicator is added for each affected
predictor so the model can distinguish observed from imputed values.

The decision threshold maximizes balanced accuracy on training predictions. Final
metrics are calculated once on the untouched test partition.

## Models

1. **Prevalence baseline:** assigns the training positive rate to every test record.
2. **Risk factors only:** demographics, lifestyle, environment, medical history,
   and lung function.
3. **Risk factors + symptoms:** the same predictors plus six symptom indicators.

Logistic regression keeps the workflow interpretable and provides odds-ratio
outputs. Coefficients are associations within a synthetic, heavily repaired
dataset, not causal effects.
