-- ============================================================
-- SQUH Hospital Database - Complete SQL Script (SQLite)
-- ============================================================

-- Drop old objects (safe re-run)
DROP VIEW  IF EXISTS vw_public_schedule;
DROP TABLE IF EXISTS appointments;
DROP TABLE IF EXISTS patients;

-- ============================================================
-- 1. TABLES
-- ============================================================
CREATE TABLE patients (
    patient_id  INTEGER PRIMARY KEY,
    name        TEXT,
    age         INTEGER,
    gender      TEXT,
    blood_type  TEXT,
    phone       TEXT,
    diagnosis   TEXT
);

CREATE TABLE appointments (
    appointment_id INTEGER PRIMARY KEY,
    patient_id     INTEGER,
    doctor         TEXT,
    department     TEXT,
    appt_date      TEXT,
    appt_time      TEXT,
    status         TEXT,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
);

-- ============================================================
-- 2. DATA - PATIENTS
-- ============================================================
INSERT INTO patients VALUES
(101, 'Mohammed Al-Harthy', 34, 'M', 'O+',  '91234567', 'Type 2 Diabetes'),
(102, 'Fatima Al-Balushi',  28, 'F', 'A+',  '92345678', 'Acute Bronchitis'),
(103, 'Salim Al-Kindi',     45, 'M', 'B-',  '93456789', 'Hypertension'),
(104, 'Aisha Al-Lawati',    52, 'F', 'AB+', '94567890', 'Migraine Disorder'),
(105, 'Khalid Al-Siyabi',   19, 'M', 'O-',  '95678901', 'Asthma');

-- ============================================================
-- 3. DATA - APPOINTMENTS
-- ============================================================
INSERT INTO appointments VALUES
(501, 101, 'Dr. Ahmed Al-Rashdi',  'Internal Medicine', '2026-12-20', '09:00', 'Scheduled'),
(502, 102, 'Dr. Maryam Al-Hinai',  'Pulmonology',       '2026-12-20', '10:30', 'Scheduled'),
(503, 103, 'Dr. Ahmed Al-Rashdi',  'Cardiology',        '2026-12-21', '11:00', 'Confirmed'),
(504, 104, 'Dr. Nasser Al-Busaidi','Neurology',         '2026-12-22', '14:00', 'Scheduled'),
(505, 105, 'Dr. Maryam Al-Hinai',  'Pulmonology',       '2026-12-23', '08:30', 'Pending');

-- ============================================================
-- 4. COMPLEX VIEW - Non-sensitive public schedule
--    Hides: phone, blood_type, diagnosis, exact age
-- ============================================================
CREATE VIEW vw_public_schedule AS
SELECT
    a.appointment_id AS appt_id,
    p.name           AS patient_name,
    a.doctor,
    a.department,
    a.appt_date,
    a.appt_time,
    a.status,
    CASE
        WHEN p.age < 18  THEN 'Minor'
        WHEN p.age <= 35 THEN 'Young Adult'
        WHEN p.age <= 60 THEN 'Middle Aged'
        ELSE 'Senior'
    END AS age_band,
    ROW_NUMBER() OVER (
        PARTITION BY a.doctor
        ORDER BY a.appt_date, a.appt_time
    ) AS doctor_seq
FROM appointments a
JOIN patients p ON p.patient_id = a.patient_id;

-- ============================================================
-- 5. VERIFICATION QUERIES (optional)
-- ============================================================
-- SELECT COUNT(*) FROM patients;
-- SELECT COUNT(*) FROM appointments;
-- SELECT * FROM vw_public_schedule ORDER BY appt_date, appt_time;
