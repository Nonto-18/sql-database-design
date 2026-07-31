-- ============================================================
-- create_tables.sql
-- University Course Management System
-- Normalised schema (3NF) | SQLite compatible
-- ============================================================

PRAGMA foreign_keys = ON;

-- ── FACULTY ──────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS faculty (
    faculty_id   INTEGER PRIMARY KEY AUTOINCREMENT,
    name         TEXT    NOT NULL UNIQUE,
    dean         TEXT    NOT NULL,
    established  INTEGER NOT NULL
);

-- ── DEPARTMENT ───────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS department (
    department_id INTEGER PRIMARY KEY AUTOINCREMENT,
    faculty_id    INTEGER NOT NULL REFERENCES faculty(faculty_id) ON DELETE RESTRICT,
    name          TEXT    NOT NULL UNIQUE,
    head_of_dept  TEXT    NOT NULL
);

-- ── LECTURER ─────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS lecturer (
    lecturer_id   INTEGER PRIMARY KEY AUTOINCREMENT,
    department_id INTEGER NOT NULL REFERENCES department(department_id) ON DELETE RESTRICT,
    first_name    TEXT    NOT NULL,
    last_name     TEXT    NOT NULL,
    email         TEXT    NOT NULL UNIQUE,
    title         TEXT    NOT NULL CHECK(title IN ('Dr', 'Prof', 'Mr', 'Ms', 'Mrs'))
);

-- ── STUDENT ──────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS student (
    student_id    INTEGER PRIMARY KEY AUTOINCREMENT,
    department_id INTEGER NOT NULL REFERENCES department(department_id) ON DELETE RESTRICT,
    first_name    TEXT    NOT NULL,
    last_name     TEXT    NOT NULL,
    email         TEXT    NOT NULL UNIQUE,
    year_of_study INTEGER NOT NULL CHECK(year_of_study BETWEEN 1 AND 4),
    gpa           REAL             CHECK(gpa BETWEEN 0 AND 100),
    enrol_year    INTEGER NOT NULL
);

-- ── COURSE ───────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS course (
    course_id     INTEGER PRIMARY KEY AUTOINCREMENT,
    department_id INTEGER NOT NULL REFERENCES department(department_id),
    lecturer_id   INTEGER NOT NULL REFERENCES lecturer(lecturer_id),
    course_code   TEXT    NOT NULL UNIQUE,
    name          TEXT    NOT NULL,
    credits       INTEGER NOT NULL CHECK(credits IN (8, 16, 24, 32)),
    semester      INTEGER NOT NULL CHECK(semester IN (1, 2))
);

-- ── ENROLMENT (junction: Student ↔ Course) ───────────────────
CREATE TABLE IF NOT EXISTS enrolment (
    enrolment_id  INTEGER PRIMARY KEY AUTOINCREMENT,
    student_id    INTEGER NOT NULL REFERENCES student(student_id)  ON DELETE CASCADE,
    course_id     INTEGER NOT NULL REFERENCES course(course_id)    ON DELETE RESTRICT,
    enrol_date    TEXT    NOT NULL,
    status        TEXT    NOT NULL DEFAULT 'Active'
                          CHECK(status IN ('Active', 'Completed', 'Withdrawn', 'Failed')),
    UNIQUE(student_id, course_id)
);

-- ── ASSESSMENT ───────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS assessment (
    assessment_id INTEGER PRIMARY KEY AUTOINCREMENT,
    course_id     INTEGER NOT NULL REFERENCES course(course_id) ON DELETE CASCADE,
    name          TEXT    NOT NULL,
    type          TEXT    NOT NULL CHECK(type IN ('Test', 'Assignment', 'Exam', 'Practical', 'Project')),
    total_marks   INTEGER NOT NULL CHECK(total_marks > 0),
    weight_pct    REAL    NOT NULL CHECK(weight_pct > 0 AND weight_pct <= 100),
    due_date      TEXT    NOT NULL
);

-- ── RESULT (junction: Student ↔ Assessment) ──────────────────
CREATE TABLE IF NOT EXISTS result (
    result_id      INTEGER PRIMARY KEY AUTOINCREMENT,
    student_id     INTEGER NOT NULL REFERENCES student(student_id)         ON DELETE CASCADE,
    assessment_id  INTEGER NOT NULL REFERENCES assessment(assessment_id)   ON DELETE CASCADE,
    marks_earned   REAL    NOT NULL CHECK(marks_earned >= 0),
    submission_dt  TEXT    NOT NULL,
    UNIQUE(student_id, assessment_id)
);

-- ── INDEXES for query performance ────────────────────────────
CREATE INDEX IF NOT EXISTS idx_enrolment_student  ON enrolment(student_id);
CREATE INDEX IF NOT EXISTS idx_enrolment_course   ON enrolment(course_id);
CREATE INDEX IF NOT EXISTS idx_result_student     ON result(student_id);
CREATE INDEX IF NOT EXISTS idx_result_assessment  ON result(assessment_id);
CREATE INDEX IF NOT EXISTS idx_course_department  ON course(department_id);
CREATE INDEX IF NOT EXISTS idx_student_department ON student(department_id);
