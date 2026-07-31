-- ============================================================
-- 03_aggregations.sql
-- Aggregate analytics for the university database
-- ============================================================

-- Q1: Total students enrolled per course
SELECT
    c.course_code,
    c.name                        AS course_name,
    COUNT(e.student_id)           AS total_enrolled,
    SUM(CASE WHEN e.status = 'Completed' THEN 1 ELSE 0 END) AS completed,
    SUM(CASE WHEN e.status = 'Failed'    THEN 1 ELSE 0 END) AS failed,
    ROUND(
        100.0 * SUM(CASE WHEN e.status = 'Failed' THEN 1 ELSE 0 END)
              / COUNT(e.student_id), 1
    )                             AS failure_rate_pct
FROM course c
JOIN enrolment e ON c.course_id = e.course_id
GROUP BY c.course_id
ORDER BY total_enrolled DESC;


-- Q2: Average marks per assessment with pass rate
SELECT
    c.course_code,
    a.name                        AS assessment,
    a.type,
    a.total_marks,
    COUNT(r.result_id)            AS submissions,
    ROUND(AVG(r.marks_earned), 2) AS avg_marks,
    ROUND(AVG(r.marks_earned / a.total_marks * 100), 2) AS avg_pct,
    SUM(CASE WHEN (r.marks_earned / a.total_marks) >= 0.50 THEN 1 ELSE 0 END)
                                  AS passes,
    ROUND(
        100.0 * SUM(CASE WHEN (r.marks_earned / a.total_marks) >= 0.50 THEN 1 ELSE 0 END)
              / COUNT(r.result_id), 1
    )                             AS pass_rate_pct
FROM assessment a
JOIN course c ON a.course_id = c.course_id
LEFT JOIN result r ON a.assessment_id = r.assessment_id
GROUP BY a.assessment_id
ORDER BY c.course_code, avg_pct DESC;


-- Q3: Department performance summary
SELECT
    d.name                        AS department,
    COUNT(DISTINCT s.student_id)  AS total_students,
    ROUND(AVG(s.gpa), 2)         AS avg_gpa,
    COUNT(DISTINCT c.course_id)   AS courses_offered,
    COUNT(DISTINCT l.lecturer_id) AS lecturers
FROM department d
LEFT JOIN student  s ON d.department_id = s.department_id
LEFT JOIN course   c ON d.department_id = c.department_id
LEFT JOIN lecturer l ON d.department_id = l.department_id
GROUP BY d.department_id
ORDER BY avg_gpa DESC;


-- Q4: Top 10 highest-performing students (weighted average)
SELECT
    s.student_id,
    s.first_name || ' ' || s.last_name  AS student_name,
    d.name                              AS department,
    s.year_of_study,
    ROUND(AVG(r.marks_earned / a.total_marks * 100), 2) AS weighted_avg_pct,
    COUNT(DISTINCT e.course_id)          AS courses_enrolled
FROM student s
JOIN department d  ON s.department_id  = d.department_id
JOIN enrolment e   ON s.student_id     = e.student_id
JOIN result    r   ON s.student_id     = r.student_id
JOIN assessment a  ON r.assessment_id  = a.assessment_id
GROUP BY s.student_id
HAVING COUNT(r.result_id) >= 3
ORDER BY weighted_avg_pct DESC
LIMIT 10;


-- Q5: Lecturer workload (courses + enrolled students)
SELECT
    l.title || ' ' || l.first_name || ' ' || l.last_name AS lecturer,
    d.name                              AS department,
    COUNT(DISTINCT c.course_id)         AS courses_taught,
    COUNT(DISTINCT e.student_id)        AS total_students,
    ROUND(
        1.0 * COUNT(DISTINCT e.student_id) / NULLIF(COUNT(DISTINCT c.course_id), 0), 1
    )                                   AS avg_students_per_course
FROM lecturer l
JOIN department d ON l.department_id = d.department_id
LEFT JOIN course    c ON l.lecturer_id = c.lecturer_id
LEFT JOIN enrolment e ON c.course_id   = e.course_id
GROUP BY l.lecturer_id
ORDER BY total_students DESC;
