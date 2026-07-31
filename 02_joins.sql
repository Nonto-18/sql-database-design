-- ============================================================
-- 02_joins.sql
-- JOIN queries: INNER, LEFT, subqueries
-- ============================================================

-- Q1: Students with their results (INNER JOIN across 4 tables)
SELECT s.first_name || ' ' || s.last_name AS student,
       c.course_code, a.name AS assessment,
       r.marks_earned, a.total_marks,
       ROUND(r.marks_earned / a.total_marks * 100, 1) AS pct
FROM result r
JOIN student    s ON r.student_id    = s.student_id
JOIN assessment a ON r.assessment_id = a.assessment_id
JOIN course     c ON a.course_id     = c.course_id
ORDER BY pct DESC
LIMIT 20;

-- Q2: Lecturers with no courses assigned (LEFT JOIN)
SELECT l.lecturer_id, l.title || ' ' || l.first_name || ' ' || l.last_name AS lecturer
FROM lecturer l
LEFT JOIN course c ON l.lecturer_id = c.lecturer_id
WHERE c.course_id IS NULL;

-- Q3: Students who have never submitted a result
SELECT s.student_id, s.first_name || ' ' || s.last_name AS student
FROM student s
WHERE s.student_id NOT IN (SELECT DISTINCT student_id FROM result)
ORDER BY s.student_id;
