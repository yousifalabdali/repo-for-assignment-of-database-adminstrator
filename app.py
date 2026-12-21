import sqlite3
from flask import Flask, render_template_string

DB_NAME = "hospital.db"
app = Flask(__name__)

HTML_TEMPLATE = """
<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>SQUH</title>
<style>
body{font-family:Arial;margin:20px}
table{border-collapse:collapse;margin-bottom:25px}
th,td{border:1px solid #999;padding:6px 10px}
th{background:#eee}
</style></head>
<body>
<h1>SQUH - Flask &amp; SQLite</h1>

<h2>1. Patients (Full)</h2>
<table>
<tr><th>ID</th><th>Name</th><th>Age</th><th>Gender</th><th>Phone</th><th>Diagnosis</th></tr>
{% for r in patients %}<tr>{% for c in r %}<td>{{ c }}</td>{% endfor %}</tr>{% endfor %}
</table>

<h2>2. Appointments</h2>
<table>
<tr><th>ID</th><th>PatientID</th><th>Doctor</th><th>Dept</th><th>Date</th><th>Time</th><th>Status</th></tr>
{% for r in appointments %}<tr>{% for c in r %}<td>{{ c }}</td>{% endfor %}</tr>{% endfor %}
</table>

<h2>3. Public View (non-sensitive)</h2>
<table>
<tr><th>ApptID</th><th>Patient</th><th>Doctor</th><th>Dept</th><th>Date</th><th>Time</th></tr>
{% for r in view_data %}<tr>{% for c in r %}<td>{{ c }}</td>{% endfor %}</tr>{% endfor %}
</table>
</body></html>
"""

def init_db():
    conn = sqlite3.connect(DB_NAME)
    cur = conn.cursor()

    # --- CREATE TABLES ---
    cur.execute("""CREATE TABLE IF NOT EXISTS patients(
        patient_id INTEGER PRIMARY KEY, name TEXT, age INTEGER,
        gender TEXT, blood_type TEXT, phone TEXT, diagnosis TEXT)""")

    cur.execute("""CREATE TABLE IF NOT EXISTS appointments(
        appointment_id INTEGER PRIMARY KEY, patient_id INTEGER,
        doctor TEXT, department TEXT, appt_date TEXT, appt_time TEXT, status TEXT,
        FOREIGN KEY(patient_id) REFERENCES patients(patient_id))""")

    # --- INSERT DATA ---
    cur.executemany("INSERT OR IGNORE INTO patients VALUES(?,?,?,?,?,?,?)", [
        (101, "Mohammed Al-Harthy", 34, "M", "O+",  "91234567", "Type 2 Diabetes"),
        (102, "Fatima Al-Balushi",  28, "F", "A+",  "92345678", "Acute Bronchitis"),
        (103, "Salim Al-Kindi",     45, "M", "B-",  "93456789", "Hypertension"),
        (104, "Aisha Al-Lawati",    52, "F", "AB+", "94567890", "Migraine Disorder"),
        (105, "Khalid Al-Siyabi",   19, "M", "O-",  "95678901", "Asthma"),
    ])

    cur.executemany("INSERT OR IGNORE INTO appointments VALUES(?,?,?,?,?,?,?)", [
        (501, 101, "Dr. Ahmed Al-Rashdi",  "Internal Medicine", "2026-12-20", "09:00", "Scheduled"),
        (502, 102, "Dr. Maryam Al-Hinai",  "Pulmonology",       "2026-12-20", "10:30", "Scheduled"),
        (503, 103, "Dr. Ahmed Al-Rashdi",  "Cardiology",        "2026-12-21", "11:00", "Confirmed"),
        (504, 104, "Dr. Nasser Al-Busaidi","Neurology",         "2026-12-22", "14:00", "Scheduled"),
        (505, 105, "Dr. Maryam Al-Hinai",  "Pulmonology",       "2026-12-23", "08:30", "Pending"),
    ])

    # --- CREATE VIEW ---
    cur.execute("DROP VIEW IF EXISTS vw_public_schedule")
    cur.execute("""CREATE VIEW vw_public_schedule AS
        SELECT a.appointment_id AS appt_id, p.name AS patient_name,
               a.doctor, a.department, a.appt_date, a.appt_time, a.status,
               CASE WHEN p.age < 18 THEN 'Minor'
                    WHEN p.age <= 35 THEN 'Young Adult'
                    WHEN p.age <= 60 THEN 'Middle Aged'
                    ELSE 'Senior' END AS age_band
        FROM appointments a
        JOIN patients p ON p.patient_id = a.patient_id""")

    conn.commit()
    conn.close()


@app.route("/")
def index():
    conn = sqlite3.connect(DB_NAME)
    cur = conn.cursor()
    patients = cur.execute("SELECT * FROM patients ORDER BY patient_id").fetchall()
    appointments = cur.execute("SELECT * FROM appointments ORDER BY appointment_id").fetchall()
    view_data = cur.execute(
        "SELECT appt_id, patient_name, doctor, department, appt_date, appt_time "
        "FROM vw_public_schedule ORDER BY appt_date, appt_time"
    ).fetchall()
    conn.close()
    return render_template_string(
        HTML_TEMPLATE,
        patients=patients,
        appointments=appointments,
        view_data=view_data,
    )


if __name__ == "__main__":
    init_db()
    app.run(debug=True)
