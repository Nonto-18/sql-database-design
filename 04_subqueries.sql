-- ============================================================
-- 04_subqueries.sql
-- Subqueries, CTEs, EXISTS
-- ============================================================

-- Q1: Students with GPA above their department average
SELECT s.first_name || ' ' || s.last_name AS student,
       d.name AS department, s.gpa,
       ROUND(dept_avg.avg_gpa, 2) AS dept_avg_gpa,
       ROUND(s.gpa - dept_avg.avg_gpa, 2) AS above_avg_by
FROM student s
JOIN department d ON s.department_id = d.department_id
JOIN (
    SELECT department_id, AVG(gpa) AS avg_gpa
    FROM student
    GROUP BY department_id
) dept_avg ON s.department_id = dept_avg.department_id
WHERE s.gpa > dept_avg.avg_gpa
ORDER BY above_avg_by DESC
LIMIT 15;

-- Q2: Courses where all assessments have been submitted by at least 5 students
SELECT c.course_code, c.name AS course_name
FROM course c
WHERE NOT EXISTS (
    SELECT 1 FROM assessment a
    WHERE a.course_id = c.course_id
    AND (SELECT COUNT(*) FROM result r WHERE r.assessment_id = a.assessment_id) < 5
);

-- Q3: Students enrolled in both STA101 and CSC101
SELECT s.first_name || ' ' || s.last_name AS student
FROM student s
WHERE s.student_id IN (
    SELECT e.student_id FROM enrolment e
    JOIN course c ON e.course_id = c.course_id
    WHERE c.course_code = 'STA101'
)
AND s.student_id IN (
    SELECT e.student_id FROM enrolment e
    JOIN course c ON e.course_id = c.course_id
    WHERE c.course_code = 'CSC101'
);
