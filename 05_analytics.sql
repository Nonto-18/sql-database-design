-- ============================================================
-- 05_analytics.sql
-- Window functions, rankings, and running totals
-- ============================================================

-- Q1: Student rank within their department by GPA
SELECT
    s.student_id,
    s.first_name || ' ' || s.last_name        AS student_name,
    d.name                                    AS department,
    s.gpa,
    RANK() OVER (
        PARTITION BY s.department_id
        ORDER BY s.gpa DESC
    )                                         AS dept_rank,
    PERCENT_RANK() OVER (
        PARTITION BY s.department_id
        ORDER BY s.gpa
    )                                         AS percentile
FROM student s
JOIN department d ON s.department_id = d.department_id
ORDER BY d.name, dept_rank;


-- Q2: Running total of enrolments over time
SELECT
    DATE(enrol_date)        AS enrol_date,
    COUNT(*)                AS daily_enrolments,
    SUM(COUNT(*)) OVER (
        ORDER BY DATE(enrol_date)
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    )                       AS cumulative_enrolments
FROM enrolment
GROUP BY DATE(enrol_date)
ORDER BY enrol_date;


-- Q3: Each student's best and worst assessment scores
SELECT
    s.first_name || ' ' || s.last_name         AS student_name,
    c.course_code,
    a.name                                     AS assessment,
    ROUND(r.marks_earned / a.total_marks * 100, 1) AS score_pct,
    ROUND(AVG(r.marks_earned / a.total_marks * 100)
        OVER (PARTITION BY r.student_id, c.course_id), 1) AS avg_in_course,
    ROUND(MAX(r.marks_earned / a.total_marks * 100)
        OVER (PARTITION BY r.student_id, c.course_id), 1) AS best_in_course,
    ROUND(MIN(r.marks_earned / a.total_marks * 100)
        OVER (PARTITION BY r.student_id, c.course_id), 1) AS worst_in_course
FROM result r
JOIN student    s ON r.student_id    = s.student_id
JOIN assessment a ON r.assessment_id = a.assessment_id
JOIN course     c ON a.course_id     = c.course_id
ORDER BY student_name, c.course_code, score_pct DESC;


-- Q4: Course pass rate compared to university average (benchmarking)
WITH course_stats AS (
    SELECT
        c.course_code,
        c.name AS course_name,
        COUNT(r.result_id) AS submissions,
        ROUND(AVG(r.marks_earned / a.total_marks * 100), 2) AS avg_score,
        ROUND(
            100.0 * SUM(CASE WHEN (r.marks_earned / a.total_marks) >= 0.50 THEN 1 ELSE 0 END)
                  / COUNT(r.result_id), 1
        ) AS pass_rate
    FROM course c
    JOIN assessment a ON c.course_id = a.course_id
    JOIN result r     ON a.assessment_id = r.assessment_id
    GROUP BY c.course_id
),
univ_avg AS (
    SELECT ROUND(AVG(avg_score), 2) AS university_avg_score FROM course_stats
)
SELECT
    cs.course_code,
    cs.course_name,
    cs.avg_score,
    ua.university_avg_score,
    ROUND(cs.avg_score - ua.university_avg_score, 2) AS vs_university_avg,
    cs.pass_rate,
    CASE
        WHEN cs.avg_score >= ua.university_avg_score THEN 'Above Average'
        ELSE 'Below Average'
    END AS performance_band
FROM course_stats cs, univ_avg ua
ORDER BY vs_university_avg DESC;
