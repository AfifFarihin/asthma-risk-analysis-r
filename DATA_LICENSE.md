# Dataset Attribution and License

## Upstream Source

- **Title:** Asthma Disease Dataset
- **Creator:** Rabie El Kharoua
- **Source:** https://www.kaggle.com/datasets/rabieelkharoua/asthma-disease-dataset
- **License:** Creative Commons Attribution 4.0 International (CC BY 4.0)
- **License text:** https://creativecommons.org/licenses/by/4.0/

## Adaptation Used Here

`data/raw/asthma_course_dataset.csv` is a course-provided adaptation used for a
data cleaning assignment. Compared with the upstream dataset, it:

- removes the `PatientID` and `DoctorInCharge` fields;
- contains 11,072 rather than 2,392 records;
- introduces missing values, malformed numeric strings, invalid category values,
  and out-of-range measurements.

The repository therefore does not describe this file as an unchanged copy of the
upstream source. The file is redistributed under the upstream CC BY 4.0 terms with
attribution and an explicit description of known modifications.

No names, contact details, patient IDs, dates of birth, addresses, or free-text
clinical notes are present in the adapted file.
