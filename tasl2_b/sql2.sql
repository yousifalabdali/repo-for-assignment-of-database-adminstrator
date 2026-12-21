CREATE TABLE squh_patients (
    patient_id       NUMBER(6)      PRIMARY KEY,
    full_name        VARCHAR2(100)  NOT NULL,
    age              NUMBER(3)      CHECK (age >= 0),
    gender           CHAR(1)        CHECK (gender IN ('M', 'F')),
    blood_group      VARCHAR2(5),
    phone_number     VARCHAR2(15),
    confidential_dx  VARCHAR2(150)
);

CREATE TABLE squh_appointments (
    appointment_id   NUMBER(6)      PRIMARY KEY,
    patient_id       NUMBER(6)      NOT NULL,
    doctor_name      VARCHAR2(100)  NOT NULL,
    department_name  VARCHAR2(60)   NOT NULL,
    appt_date        DATE           NOT NULL,
    appt_time        VARCHAR2(10)   NOT NULL,
    status           VARCHAR2(20)   DEFAULT 'Scheduled',
    CONSTRAINT fk_appt_patient FOREIGN KEY (patient_id)
        REFERENCES squh_patients(patient_id)
);
