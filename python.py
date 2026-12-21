import sqlite3
from flask import Flask, render_template_string

app = Flask(__name__)
DB_NAME = "squh_hospital.db"


def init_db():
    conn = sqlite3.connect(DB_NAME)
    cur = conn.cursor()

    cur.execute("""
        CREATE TABLE IF NOT EXISTS patients (
            patient_id INTEGER PRIMARY KEY,
            full_name TEXT NOT NULL,
            age INTEGER,
            gender TEXT,
            phone_number TEXT,
            confidential_dx TEXT
        )
    """)

    cur.execute("""
        CREATE TABLE IF NOT EXISTS appointments (
            appointment_id INTEGER PRIMARY KEY,
            patient_id INTEGER NOT NULL,
            doctor_name TEXT NOT NULL,
            department TEXT NOT NULL,
            appt_date TEXT NOT NULL,
            appt_time TEXT NOT NULL,
            FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
        )
    """)

    cur.executemany(
        "INSERT OR IGNORE INTO patients VALUES (?, ?, ?, ?, ?, ?)",
        [
            (101, "Mohammed Al-Harthy", 34, "M", "91234567", "Type 2 Diabetes"),
            (102, "Fatima Al-Balushi", 28, "F", "92345678", "Acute Bronchitis"),
            (103, "Salim Al-Kindi", 45, "M", "93456789", "Hypertension"),
            (104, "Aisha Al-Lawati", 52, "F", "94567890", "Migraine Disorder"),
        ],
    )

    cur.executemany(
        "INSERT OR IGNORE INTO appointments VALUES (?, ?, ?, ?, ?, ?)",
        [
            (501, 101, "Dr. Ahmed Al-Rashdi", "Internal Medicine", "2026-12-20", "09:00"),
            (502, 102, "Dr. Maryam Al-Hinai", "Pulmonology", "2026-12-20", "10:30"),
            (503, 103, "Dr. Ahmed Al-Rashdi", "Cardiology", "2026-12-21", "11:00"),
            (504, 104, "Dr. Nasser Al-Busaidi", "Neurology", "2026-12-22", "14:00"),
        ],
    )

    cur.execute("""
        CREATE VIEW IF NOT EXISTS vw_public_schedule AS
        SELECT
            a.appointment_id,
            p.full_name AS patient_name,
            a.doctor_name,
            a.department,
            a.appt_date,
            a.appt_time
        FROM appointments a
        JOIN patients p ON a.patient_id = p.patient_id
    """)

    conn.commit()
    conn.close()


HTML_TEMPLATE = """
<!DOCTYPE html>
<html>
<head>
    <title>SQUH Database - Task 2c</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 30px; background: #f8f9fa; }
        h1, h2 { color: #1b365d; }
        table { border-collapse: collapse; width: 100%; margin-bottom: 25px; background: #fff; }
        th, td { border: 1px solid #ccc; padding: 8px 12px; text-align: left; }
        th { background: #1b365d; color: #fff; }
    </style>
</head>
<body>
    <h1>Sultan Qaboos University Hospital (SQUH) - Flask & SQLite</h1>
    <h2>1. Patients Table (Full Data)</h2>
    <table>
        <tr><th>ID</th><th>Name</th><th>Age</th><th>Gender</th><th>Phone</th><th>Confidential Diagnosis</th></tr>
        {% for row in patients %}<tr>{% for col in row %}<td>{{ col }}</td>{% endfor %}</tr>{% endfor %}
    </table>
    <h2>2. Appointments Table</h2>
    <table>
        <tr><th>Appt ID</th><th>Patient ID</th><th>Doctor</th><th>Department</th><th>Date</th><th>Time</th></tr>
        {% for row in appointments %}<tr>{% for col in row %}<td>{{ col }}</td>{% endfor %}</tr>{% endfor %}
    </table>
    <h2>3. SQL View: vw_public_schedule (Non-Sensitive Data Only)</h2>
    <table>
        <tr><th>Appt ID</th><th>Patient Name</th><th>Doctor</th><th>Department</th><th>Date</th><th>Time</th></tr>
        {% for row in view_data %}<tr>{% for col in row %}<td>{{ col }}</td>{% endfor %}</tr>{% endfor %}
    </table>
</body>
</html>
"""


@app.route("/")
def index():
    conn = sqlite3.connect(DB_NAME)
    cur = conn.cursor()
    patients = cur.execute("SELECT * FROM patients").fetchall()
    appointments = cur.execute("SELECT * FROM appointments").fetchall()
    view_data = cur.execute("SELECT * FROM vw_public_schedule ORDER BY appt_date").fetchall()
    conn.close()
    return render_template_string(
        HTML_TEMPLATE, patients=patients, appointments=appointments, view_data=view_data
    )


if __name__ == "__main__":
    init_db()
    app.run(debug=True)
