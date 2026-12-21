LOAD DATA
INFILE 'C:\squh_load\appointments.csv'
BADFILE 'C:\squh_load\appointments.bad'
DISCARDFILE 'C:\squh_load\appointments.dsc'
INTO TABLE squh_appointments
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
(
    appointment_id,
    patient_id,
    doctor_name,
    department_name,
    appt_date DATE "YYYY-MM-DD",
    appt_time,
    status
)
