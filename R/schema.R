ASTHMA_RAW_COLUMNS <- c(
  "Age", "Gender", "Ethnicity", "EducationLevel", "BMI", "Smoking",
  "PhysicalActivity", "DietQuality", "SleepQuality", "PollutionExposure",
  "PollenExposure", "DustExposure", "PetAllergy", "FamilyHistoryAsthma",
  "HistoryOfAllergies", "Eczema", "HayFever", "GastroesophagealReflux",
  "LungFunctionFEV1", "LungFunctionFVC", "Wheezing", "ShortnessOfBreath",
  "ChestTightness", "Coughing", "NighttimeSymptoms", "ExerciseInduced",
  "Diagnosis"
)

ASTHMA_CLEAN_COLUMNS <- c(
  "age", "gender", "ethnicity", "education_level", "bmi", "smoking",
  "physical_activity", "diet_quality", "sleep_quality", "pollution_exposure",
  "pollen_exposure", "dust_exposure", "pet_allergy", "family_history_asthma",
  "history_of_allergies", "eczema", "hay_fever", "gastroesophageal_reflux",
  "lung_function_fev1", "lung_function_fvc", "wheezing", "shortness_of_breath",
  "chest_tightness", "coughing", "nighttime_symptoms", "exercise_induced",
  "diagnosis"
)

ASTHMA_CONTINUOUS_RANGES <- data.frame(
  field = c(
    "age", "bmi", "physical_activity", "diet_quality", "sleep_quality",
    "pollution_exposure", "pollen_exposure", "dust_exposure",
    "lung_function_fev1", "lung_function_fvc"
  ),
  minimum = c(5, 15, 0, 0, 4, 0, 0, 0, 1, 1.5),
  maximum = c(80, 40, 10, 10, 10, 10, 10, 10, 4, 6),
  stringsAsFactors = FALSE
)

ASTHMA_CATEGORY_LEVELS <- list(
  gender = c("0", "1"),
  ethnicity = c("0", "1", "2", "3"),
  education_level = c("0", "1", "2", "3"),
  smoking = c("0", "1"),
  pet_allergy = c("0", "1"),
  family_history_asthma = c("0", "1"),
  history_of_allergies = c("0", "1"),
  eczema = c("0", "1"),
  hay_fever = c("0", "1"),
  gastroesophageal_reflux = c("0", "1"),
  wheezing = c("0", "1"),
  shortness_of_breath = c("0", "1"),
  chest_tightness = c("0", "1"),
  coughing = c("0", "1"),
  nighttime_symptoms = c("0", "1"),
  exercise_induced = c("0", "1"),
  diagnosis = c("0", "1")
)

ASTHMA_CATEGORY_LABELS <- list(
  gender = c("Male", "Female"),
  ethnicity = c("Caucasian", "African American", "Asian", "Other"),
  education_level = c("None", "High School", "Bachelor's", "Higher"),
  smoking = c("No", "Yes"),
  pet_allergy = c("No", "Yes"),
  family_history_asthma = c("No", "Yes"),
  history_of_allergies = c("No", "Yes"),
  eczema = c("No", "Yes"),
  hay_fever = c("No", "Yes"),
  gastroesophageal_reflux = c("No", "Yes"),
  wheezing = c("No", "Yes"),
  shortness_of_breath = c("No", "Yes"),
  chest_tightness = c("No", "Yes"),
  coughing = c("No", "Yes"),
  nighttime_symptoms = c("No", "Yes"),
  exercise_induced = c("No", "Yes")
)

ASTHMA_RISK_PREDICTORS <- c(
  "age", "gender", "ethnicity", "education_level", "bmi", "smoking",
  "physical_activity", "diet_quality", "sleep_quality", "pollution_exposure",
  "pollen_exposure", "dust_exposure", "pet_allergy", "family_history_asthma",
  "history_of_allergies", "eczema", "hay_fever", "gastroesophageal_reflux",
  "lung_function_fev1", "lung_function_fvc"
)

ASTHMA_SYMPTOM_PREDICTORS <- c(
  "wheezing", "shortness_of_breath", "chest_tightness", "coughing",
  "nighttime_symptoms", "exercise_induced"
)

assert_asthma_schema <- function(column_names) {
  if (!identical(column_names, ASTHMA_RAW_COLUMNS)) {
    missing <- setdiff(ASTHMA_RAW_COLUMNS, column_names)
    unexpected <- setdiff(column_names, ASTHMA_RAW_COLUMNS)
    stop(
      paste0(
        "Dataset schema does not match the expected 27 columns. Missing: ",
        paste(missing, collapse = ", "), "; unexpected: ",
        paste(unexpected, collapse = ", ")
      ),
      call. = FALSE
    )
  }
}
