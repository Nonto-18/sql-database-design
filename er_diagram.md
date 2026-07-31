# Entity-Relationship Diagram — University Course Management System

## Entities and Attributes

```
┌─────────────┐         ┌──────────────┐         ┌─────────────────┐
│   FACULTY   │         │  DEPARTMENT  │         │    LECTURER     │
│─────────────│         │──────────────│         │─────────────────│
│ faculty_id  │◄────────│ faculty_id   │◄────────│ department_id   │
│ name        │  1:N    │ department_id│  1:N    │ lecturer_id     │
│ dean        │         │ name         │         │ first_name      │
│ established │         │ head_of_dept │         │ last_name       │
└─────────────┘         └──────────────┘         │ email           │
                                                  │ title           │
                                                  └─────────────────┘
                                                          │
                                                          │ 1:N
                                                          ▼
┌─────────────┐         ┌──────────────┐         ┌─────────────────┐
│   STUDENT   │         │  ENROLMENT   │         │    COURSE       │
│─────────────│         │──────────────│         │─────────────────│
│ student_id  │◄────────│ student_id   │────────►│ course_id       │
│ first_name  │  1:N    │ course_id    │  N:1    │ department_id   │
│ last_name   │         │ enrol_date   │         │ lecturer_id     │
│ email       │         │ status       │         │ course_code     │
│ department_id│        └──────────────┘         │ name            │
│ year_of_study│                                  │ credits         │
│ gpa         │                                   │ semester        │
└─────────────┘                                   └─────────────────┘
                                                          │
                                                          │ 1:N
                                                          ▼
                              ┌──────────────┐   ┌─────────────────┐
                              │    RESULT    │   │   ASSESSMENT    │
                              │──────────────│   │─────────────────│
                              │ result_id    │◄──│ assessment_id   │
                              │ student_id   │   │ course_id       │
                              │ assessment_id│   │ name            │
                              │ marks_earned │   │ total_marks     │
                              │ submission_dt│   │ weight_pct      │
                              └──────────────┘   │ type            │
                                                  │ due_date        │
                                                  └─────────────────┘
```

## Relationships Summary

| Relationship | Cardinality | Notes |
|---|---|---|
| Faculty → Department | 1:N | Each faculty has many departments |
| Department → Lecturer | 1:N | Lecturers belong to one department |
| Department → Student | 1:N | Students belong to one department |
| Lecturer → Course | 1:N | A lecturer teaches many courses |
| Student ↔ Course | M:N | Via `enrolment` junction table |
| Course → Assessment | 1:N | A course has multiple assessments |
| Student ↔ Assessment | M:N | Via `result` table |

## Normalisation Notes

- **1NF**: All attributes are atomic; no repeating groups.
- **2NF**: No partial dependencies (all non-key attributes depend on full PK).
- **3NF**: No transitive dependencies (no non-key → non-key → non-key chains).
- `enrolment` and `result` are bridge/junction tables resolving M:N relationships.
