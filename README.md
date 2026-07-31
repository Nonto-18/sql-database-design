# 🗄️ Relational Database Design & SQL Analytics

> Full relational database design from business requirements — ER modelling, normalised schema implementation, and SQL analytical queries for a university course management system.

---

## 📌 Project Overview

This project translates a university course management system business description into a fully normalised relational database. It covers the complete database engineering workflow from ER diagram design to SQL query writing and reporting.

### Business Context
A university needs to track students, lecturers, courses, enrolments, assessments, and results across multiple departments and faculties.

---

## 📁 Project Structure

```
database-sql-analytics/
│
├── schema/
│   ├── er_diagram.md             # Entity-Relationship diagram (text representation)
│   ├── create_tables.sql         # DDL — table definitions (3NF normalised)
│   └── seed_data.sql             # Sample data inserts
│
├── queries/
│   ├── 01_basic_queries.sql      # SELECT, WHERE, ORDER BY, LIMIT
│   ├── 02_joins.sql              # INNER, LEFT, RIGHT, FULL JOINs
│   ├── 03_aggregations.sql       # GROUP BY, HAVING, aggregate functions
│   ├── 04_subqueries.sql         # Nested queries, EXISTS, IN
│   └── 05_analytics.sql          # Window functions, rankings, running totals
│
├── src/
│   └── run_queries.py            # Python runner: executes all queries via SQLite
│
├── outputs/
│   └── query_results/            # CSV exports of query results
│
├── main.py
├── requirements.txt
└── README.md
```

---

## 📊 Key Metrics & KPIs

| KPI | Method | Outcome |
|-----|--------|---------|
| Normalisation Level | Relational Design (3NF) | Redundancy eliminated |
| SQL Queries Written | DDL & DML (Joins, Aggregations) | 10+ analytical queries |
| Schema Entities | ER Diagram → SQL | Full RDBMS from scratch |
| Analytical Output | Window Functions, Rankings | Business intelligence queries |

---

## 🗂️ Database Schema (Entities)

| Entity | Description |
|--------|-------------|
| `faculty` | University faculties |
| `department` | Departments within faculties |
| `lecturer` | Lecturers and their departments |
| `course` | Courses offered |
| `student` | Enrolled students |
| `enrolment` | Student ↔ Course junction |
| `assessment` | Assessments per course |
| `result` | Student results per assessment |

---

## ⚙️ Setup & Usage

```bash
git clone https://github.com/yourusername/database-sql-analytics.git
cd database-sql-analytics
pip install -r requirements.txt

# Run full pipeline (creates DB, seeds data, runs all queries)
python main.py
```

The database runs on **SQLite** (no server required). All queries are also valid for PostgreSQL/MySQL with minor syntax adjustments.

---

## 👩‍💻 Author

**Nontobeko Magagula** | University of Limpopo
