# Data Dictionary

The ranges and category codes below come from the course-provided description.
Values outside these domains are retained in the raw file, counted in the audit,
and converted to missing values during cleaning.

| Field | Type | Definition and valid domain |
|---|---|---|
| `Age` | Continuous | Age in years, 5 to 80 |
| `Gender` | Category | 0 male, 1 female |
| `Ethnicity` | Category | 0 Caucasian, 1 African American, 2 Asian, 3 other |
| `EducationLevel` | Category | 0 none, 1 high school, 2 bachelor's, 3 higher |
| `BMI` | Continuous | Body mass index, 15 to 40 |
| `Smoking` | Binary | 0 no, 1 yes |
| `PhysicalActivity` | Continuous | Weekly activity hours, 0 to 10 |
| `DietQuality` | Continuous | Diet quality score, 0 to 10 |
| `SleepQuality` | Continuous | Sleep quality score, 4 to 10 |
| `PollutionExposure` | Continuous | Pollution exposure score, 0 to 10 |
| `PollenExposure` | Continuous | Pollen exposure score, 0 to 10 |
| `DustExposure` | Continuous | Dust exposure score, 0 to 10 |
| `PetAllergy` | Binary | 0 no, 1 yes |
| `FamilyHistoryAsthma` | Binary | Family history of asthma, 0 no, 1 yes |
| `HistoryOfAllergies` | Binary | Allergy history, 0 no, 1 yes |
| `Eczema` | Binary | Eczema, 0 no, 1 yes |
| `HayFever` | Binary | Hay fever, 0 no, 1 yes |
| `GastroesophagealReflux` | Binary | Gastroesophageal reflux, 0 no, 1 yes |
| `LungFunctionFEV1` | Continuous | Forced expiratory volume in one second, 1 to 4 liters |
| `LungFunctionFVC` | Continuous | Forced vital capacity, 1.5 to 6 liters |
| `Wheezing` | Binary | Wheezing, 0 no, 1 yes |
| `ShortnessOfBreath` | Binary | Shortness of breath, 0 no, 1 yes |
| `ChestTightness` | Binary | Chest tightness, 0 no, 1 yes |
| `Coughing` | Binary | Coughing, 0 no, 1 yes |
| `NighttimeSymptoms` | Binary | Nighttime symptoms, 0 no, 1 yes |
| `ExerciseInduced` | Binary | Exercise-induced symptoms, 0 no, 1 yes |
| `Diagnosis` | Binary outcome | Asthma diagnosis, 0 no, 1 yes |
