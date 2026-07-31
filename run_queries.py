"""
run_queries.py
--------------
Creates the SQLite database, seeds it with realistic data,
runs all SQL query files, and exports results to CSV.

Usage:
    python src/run_queries.py
    # or called from main.py
"""

import sqlite3
import pandas as pd
import numpy as np
import random
from pathlib import Path
from datetime import date, timedelta

np.random.seed(42)
random.seed(42)

DB_PATH      = Path("outputs/university.db")
OUTPUT_DIR   = Path("outputs/query_results")
SCHEMA_DIR   = Path("schema")
QUERIES_DIR  = Path("queries")

DB_PATH.parent.mkdir(parents=True, exist_ok=True)
OUTPUT_DIR.mkdir(parents=True, exist_ok=True)


# ── SEED DATA ────────────────────────────────────────────────────────────────

def seed_database(conn: sqlite3.Connection):
    cur = conn.cursor()

    # Faculties
    faculties = [
        ("Science & Agriculture", "Prof. M. Sithole", 1959),
        ("Humanities", "Prof. L. Dlamini", 1962),
        ("Management & Law", "Prof. R. Mokgophi", 1970),
        ("Health Sciences", "Prof. N. Baloyi", 1985),
        ("Education", "Prof. T. Ramphele", 1968),
    ]
    cur.executemany("INSERT OR IGNORE INTO faculty(name, dean, established) VALUES (?,?,?)", faculties)

    # Departments
    departments = [
        (1, "Statistics & Mathematics", "Dr. A. Mokoena"),
        (1, "Computer Science", "Dr. B. Nkosi"),
        (1, "Physics & Chemistry", "Prof. C. Langa"),
        (2, "Languages & Literature", "Dr. D. Mahlangu"),
        (2, "History & Philosophy", "Dr. E. Zulu"),
        (3, "Accounting", "Prof. F. Dube"),
        (3, "Economics", "Dr. G. Mthembu"),
        (4, "Nursing", "Prof. H. Khumalo"),
        (4, "Public Health", "Dr. I. Sibiya"),
        (5, "Education Studies", "Dr. J. Molefe"),
    ]
    cur.executemany("INSERT OR IGNORE INTO department(faculty_id, name, head_of_dept) VALUES (?,?,?)", departments)

    # Lecturers
    titles   = ["Dr", "Prof", "Dr", "Dr", "Ms", "Mr"]
    fnames   = ["Sipho","Nomsa","Thabo","Lerato","Bongani","Zanele","Kagiso","Mpho","Lindiwe","Andile"]
    lnames   = ["Dlamini","Nkosi","Sithole","Mokoena","Mthembu","Zulu","Langa","Sibiya","Mahlangu","Molefe"]
    lecturers = []
    for i in range(20):
        dept_id = (i % 10) + 1
        fn      = fnames[i % len(fnames)]
        ln      = lnames[(i + 3) % len(lnames)]
        title   = titles[i % len(titles)]
        email   = f"{fn.lower()}.{ln.lower()}{i}@ul.ac.za"
        lecturers.append((dept_id, fn, ln, email, title))
    cur.executemany("INSERT OR IGNORE INTO lecturer(department_id,first_name,last_name,email,title) VALUES (?,?,?,?,?)", lecturers)

    # Courses
    course_data = [
        (1, 1, "STA101", "Introduction to Statistics", 16, 1),
        (1, 1, "STA201", "Applied Linear Regression", 16, 2),
        (1, 1, "STA301", "Time Series Analysis", 16, 1),
        (1, 2, "CSC101", "Introduction to Programming", 16, 1),
        (1, 2, "CSC201", "Data Structures & Algorithms", 16, 2),
        (1, 2, "CSC301", "Database Systems", 16, 1),
        (2, 3, "PHY101", "Physics I", 16, 1),
        (3, 4, "ENG101", "English Communication", 8, 1),
        (6, 5, "ACC101", "Financial Accounting", 24, 1),
        (7, 6, "ECO101", "Microeconomics", 16, 1),
        (7, 7, "ECO201", "Econometrics", 16, 2),
        (1, 8, "STA401", "Design of Experiments", 16, 2),
    ]
    cur.executemany("INSERT OR IGNORE INTO course(department_id,lecturer_id,course_code,name,credits,semester) VALUES (?,?,?,?,?,?)", course_data)

    # Students (150)
    student_fnames = ["Nontobeko","Sipho","Lerato","Thabo","Nomsa","Kagiso","Zanele","Bongani","Mpho","Lindiwe",
                      "Andile","Sifiso","Thandeka","Lungelo","Nompumelelo","Sibusiso","Ayanda","Mthokozisi","Nokukhanya","Lwazi"]
    student_lnames = ["Magagula","Dlamini","Nkosi","Sithole","Mokoena","Mthembu","Zulu","Langa","Sibiya","Mahlangu",
                      "Molefe","Khumalo","Vilakazi","Ndlovu","Mhlongo","Shabalala","Zwane","Hadebe","Myeni","Cele"]
    students = []
    for i in range(150):
        dept_id = random.randint(1, 10)
        fn      = student_fnames[i % len(student_fnames)]
        ln      = student_lnames[(i * 3) % len(student_lnames)]
        email   = f"{fn.lower()}{i:03d}@students.ul.ac.za"
        year    = random.randint(1, 4)
        gpa     = round(random.gauss(62, 12), 1)
        gpa     = max(0, min(100, gpa))
        enrol_y = 2024 - year + 1
        students.append((dept_id, fn, ln, email, year, gpa, enrol_y))
    cur.executemany("INSERT OR IGNORE INTO student(department_id,first_name,last_name,email,year_of_study,gpa,enrol_year) VALUES (?,?,?,?,?,?,?)", students)

    cur.execute("SELECT student_id FROM student")
    student_ids = [r[0] for r in cur.fetchall()]
    cur.execute("SELECT course_id FROM course")
    course_ids = [r[0] for r in cur.fetchall()]

    # Enrolments
    enrolments = set()
    base_date  = date(2024, 2, 1)
    statuses   = ["Active", "Completed", "Completed", "Completed", "Failed", "Withdrawn"]
    for sid in student_ids:
        for cid in random.sample(course_ids, k=random.randint(2, 5)):
            if (sid, cid) not in enrolments:
                enrolments.add((sid, cid))
                enrol_d = base_date + timedelta(days=random.randint(0, 14))
                status  = random.choice(statuses)
                cur.execute("INSERT OR IGNORE INTO enrolment(student_id,course_id,enrol_date,status) VALUES (?,?,?,?)",
                            (sid, cid, str(enrol_d), status))

    # Assessments per course
    cur.execute("SELECT course_id FROM course")
    for (cid,) in cur.fetchall():
        assessments = [
            (cid, "Test 1",      "Test",       50, 20.0, "2024-03-15"),
            (cid, "Assignment 1","Assignment", 30, 15.0, "2024-04-01"),
            (cid, "Practical",   "Practical",  40, 15.0, "2024-04-20"),
            (cid, "Final Exam",  "Exam",       100,50.0, "2024-06-10"),
        ]
        cur.executemany("INSERT OR IGNORE INTO assessment(course_id,name,type,total_marks,weight_pct,due_date) VALUES (?,?,?,?,?,?)", assessments)

    # Results
    cur.execute("SELECT assessment_id, course_id, total_marks FROM assessment")
    assessments_all = cur.fetchall()
    asmnt_by_course = {}
    for aid, cid, total in assessments_all:
        asmnt_by_course.setdefault(cid, []).append((aid, total))

    cur.execute("SELECT student_id, course_id FROM enrolment WHERE status IN ('Active','Completed')")
    for sid, cid in cur.fetchall():
        for aid, total in asmnt_by_course.get(cid, []):
            marks  = round(random.gauss(total * 0.62, total * 0.15), 1)
            marks  = max(0, min(total, marks))
            sub_dt = str(date(2024, 3, 1) + timedelta(days=random.randint(0, 120)))
            cur.execute("INSERT OR IGNORE INTO result(student_id,assessment_id,marks_earned,submission_dt) VALUES (?,?,?,?)",
                        (sid, aid, marks, sub_dt))

    conn.commit()
    print("✅ Database seeded successfully.")


# ── QUERY RUNNER ─────────────────────────────────────────────────────────────

def run_all_queries(conn: sqlite3.Connection):
    query_files = sorted(QUERIES_DIR.glob("*.sql"))
    for qf in query_files:
        sql_text = qf.read_text()
        statements = [s.strip() for s in sql_text.split(";") if s.strip() and not s.strip().startswith("--")]

        print(f"\n{'='*60}")
        print(f"  {qf.name}")
        print(f"{'='*60}")

        for i, stmt in enumerate(statements, 1):
            try:
                df = pd.read_sql_query(stmt, conn)
                print(f"\n── Query {i} ({len(df)} rows) ────────────────────────")
                print(df.to_string(index=False, max_rows=10))
                out_file = OUTPUT_DIR / f"{qf.stem}_q{i}.csv"
                df.to_csv(out_file, index=False)
            except Exception as e:
                print(f"  ⚠️  Query {i} skipped: {e}")


def main():
    print("\n" + "="*60)
    print("  UNIVERSITY DATABASE — SETUP & ANALYTICS")
    print("="*60)

    if DB_PATH.exists():
        DB_PATH.unlink()

    conn = sqlite3.connect(DB_PATH)
    conn.execute("PRAGMA foreign_keys = ON")

    # Create schema
    schema_sql = (SCHEMA_DIR / "create_tables.sql").read_text()
    conn.executescript(schema_sql)
    print("✅ Schema created.")

    # Seed data
    seed_database(conn)

    # Run queries
    run_all_queries(conn)

    conn.close()
    print(f"\n✅ Database saved to {DB_PATH}")
    print(f"   Query results exported to {OUTPUT_DIR}/")


if __name__ == "__main__":
    main()
