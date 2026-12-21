INSERT INTO squh_patients (patient_id, full_name, phone_number)

VALUES (101, 'Mohammed Al-Harthy', '91234567');
 
INSERT INTO squh_patients (patient_id, full_name, phone_number)

VALUES (102, 'Fatima Al-Balushi', '92345678');
 
INSERT INTO squh_patients (patient_id, full_name, phone_number)

VALUES (103, 'Salim Al-Kindi', '93456789');
 
INSERT INTO squh_patients (patient_id, full_name, phone_number)

VALUES (104, 'Aisha Al-Lawati', '94567890');
 
INSERT INTO squh_patients (patient_id, full_name, phone_number)

VALUES (105, 'Khalid Al-Siyabi', '95678901');
 
COMMIT;
 
INSERT INTO squh_appointments (appointment_id, patient_id, department_name, doctor_name, appt_date, appt_time, status)
VALUES (501, 101, 'Internal Medicine', 'Dr. Ahmed Al-Rashdi', TO_DATE('2026-12-20','YYYY-MM-DD'), '09:00', 'Scheduled');
 
INSERT INTO squh_appointments (appointment_id, patient_id, department_name, doctor_name, appt_date, appt_time, status)
VALUES (502, 102, 'Pulmonology', 'Dr. Maryam Al-Hinai', TO_DATE('2026-12-20','YYYY-MM-DD'), '10:30', 'Scheduled');
 
INSERT INTO squh_appointments (appointment_id, patient_id, department_name, doctor_name, appt_date, appt_time, status)
VALUES (503, 103, 'Cardiology', 'Dr. Ahmed Al-Rashdi', TO_DATE('2026-12-21','YYYY-MM-DD'), '11:00', 'Confirmed');
 
INSERT INTO squh_appointments (appointment_id, patient_id, department_name, doctor_name, appt_date, appt_time, status)
VALUES (504, 104, 'Neurology', 'Dr. Nasser Al-Busaidi', TO_DATE('2026-12-22','YYYY-MM-DD'), '14:00', 'Scheduled');
 
INSERT INTO squh_appointments (appointment_id, patient_id, department_name, doctor_name, appt_date, appt_time, status)
VALUES (505, 105, 'Pulmonology', 'Dr. Maryam Al-Hinai', TO_DATE('2026-12-23','YYYY-MM-DD'), '08:30', 'Pending');
 
COMMIT;
 
SELECT * FROM vw_squh_reception_summary;
 
SELECT * FROM vw_squh_reception_summary

ORDER BY next_appt_date, appt_time;
 
CREATE OR REPLACE VIEW vw_squh_reception_summary AS

SELECT

    p.patient_id,

    p.full_name,

    CASE

        WHEN LENGTH(p.phone_number) >= 4

        THEN SUBSTR(p.phone_number, 1, 2) || '****' || SUBSTR(p.phone_number, -2)

        ELSE '****'

    END AS phone_number_masked,

    a.department_name,

    a.doctor_name,

    TO_CHAR(a.appt_date, 'DD-MON-YYYY') AS next_appt_date,

    a.appt_time,

    a.status,

    COUNT(a.appointment_id) OVER (PARTITION BY p.patient_id) AS total_appointments

FROM squh_patients p

JOIN squh_appointments a

  ON p.patient_id = a.patient_id

WHERE a.status IN ('Scheduled', 'Confirmed', 'Pending');
 
SELECT * FROM vw_squh_reception_summary;
 