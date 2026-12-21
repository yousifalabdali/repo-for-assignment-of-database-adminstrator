LOAD DATA
INFILE 'C:\squh_load\patients.csv'
BADFILE 'C:\squh_load\patients.bad'
DISCARDFILE 'C:\squh_load\patients.dsc'
INTO TABLE squh_patients
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
(
    patient_id,
    full_name,
    age,
    gender,
    blood_group,
    phone_number,
    confidential_dx
)
