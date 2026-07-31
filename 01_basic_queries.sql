-- ============================================================
-- 01_basic_queries.sql
-- Basic SELECT queries
-- ============================================================

-- Q1: All students with their department
SELECT s.student_id, s.first_name, s.last_name, d.name AS department, s.year_of_study, s.gpa
FROM student s
JOIN department d ON s.department_id = d.department_id
ORDER BY s.gpa DESC
LIMIT 20;

-- Q2: All courses with lecturer and department
SELECT c.course_code, c.name AS course_name,
       l.title || ' ' || l.last_name AS lecturer,
       d.name AS department, c.credits, c.semester
FROM course c
JOIN lecturer l ON c.lecturer_id = l.lecturer_id
JOIN department d ON c.department_id = d.department_id
ORDER BY c.course_code;

-- Q3: Students enrolled in more than 3 courses
SELECT s.first_name || ' ' || s.last_name AS student, COUNT(e.course_id) AS num_courses
FROM student s
JOIN enrolment e ON s.student_id = e.student_id
GROUP BY s.student_id
HAVING COUNT(e.course_id) > 3
ORDER BY num_courses DESC;
