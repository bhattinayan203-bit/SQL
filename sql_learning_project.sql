-- ============================================================
-- SQL Learning & Practice Project
-- Topics: SQL Basics, CRUD, Constraints, JOINs, Subqueries,
-- CASE, UNION, Views, Indexes, Functions, CTEs, Window Functions
-- Database: MySQL 8.0+
-- ============================================================

CREATE DATABASE IF NOT EXISTS ai_ml_sql_portfolio;
USE ai_ml_sql_portfolio;

-- ------------------------------------------------------------
-- 1. Create tables
-- ------------------------------------------------------------

DROP TABLE IF EXISTS employee;
DROP TABLE IF EXISTS student;
DROP TABLE IF EXISTS department;

CREATE TABLE department (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(40) NOT NULL UNIQUE
);

CREATE TABLE student (
    id INT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    age INT CHECK (age >= 16),
    email VARCHAR(100) UNIQUE,
    city VARCHAR(50) DEFAULT 'Jetpur',
    marks DECIMAL(5,2) CHECK (marks >= 0 AND marks <= 100)
);

CREATE TABLE employee (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE,
    salary DECIMAL(10,2) CHECK (salary >= 0),
    dept_id INT,
    manager_id INT NULL,
    FOREIGN KEY (dept_id) REFERENCES department(dept_id),
    FOREIGN KEY (manager_id) REFERENCES employee(emp_id)
);

-- ------------------------------------------------------------
-- 2. Insert sample data
-- ------------------------------------------------------------

INSERT INTO department (dept_id, dept_name) VALUES
(1, 'IT'),
(2, 'HR'),
(3, 'Sales'),
(4, 'Finance');

INSERT INTO student (id, name, age, email, city, marks) VALUES
(1, 'Nayan', 20, 'nayan@example.com', 'Jetpur', 95),
(2, 'Amit', 21, 'amit@example.com', 'Rajkot', 90),
(3, 'Raj', 20, 'raj@example.com', 'Jetpur', 90),
(4, 'Krish', 19, 'krish@example.com', 'Rajkot', 80),
(5, 'Yash', 22, 'yash@example.com', 'Jetpur', 75),
(6, 'Meet', 21, 'meet@example.com', 'Ahmedabad', 68),
(7, 'Dev', 19, 'dev@example.com', 'Rajkot', 60),
(8, 'Jay', 20, 'jay@example.com', 'Ahmedabad', 85);

INSERT INTO employee (emp_id, emp_name, email, salary, dept_id, manager_id) VALUES
(101, 'Aarav', 'aarav@example.com', 65000, 1, NULL),
(102, 'Diya', 'diya@example.com', 52000, 1, 101),
(103, 'Rohan', 'rohan@example.com', 48000, 2, NULL),
(104, 'Isha', 'isha@example.com', 45000, 3, NULL),
(105, 'Kabir', 'kabir@example.com', 40000, 3, 104),
(106, 'Mira', 'mira@example.com', 55000, 4, NULL);

-- ------------------------------------------------------------
-- 3. Basic SELECT, WHERE, ORDER BY, LIMIT, DISTINCT
-- ------------------------------------------------------------

SELECT * FROM student;

SELECT name, age, marks
FROM student
WHERE marks >= 80
ORDER BY marks DESC;

SELECT DISTINCT city
FROM student;

SELECT name, marks
FROM student
ORDER BY marks DESC
LIMIT 3;

-- AND, OR, NOT, IN, BETWEEN, LIKE
SELECT * FROM student
WHERE age >= 19 AND marks > 80;

SELECT * FROM student
WHERE city = 'Jetpur' OR city = 'Rajkot';

SELECT * FROM student
WHERE city NOT IN ('Jetpur');

SELECT * FROM student
WHERE marks BETWEEN 70 AND 90;

SELECT * FROM student
WHERE name LIKE 'N%';

-- ------------------------------------------------------------
-- 4. Aggregate functions, GROUP BY and HAVING
-- ------------------------------------------------------------

SELECT
    COUNT(*) AS total_students,
    AVG(marks) AS average_marks,
    MAX(marks) AS highest_marks,
    MIN(marks) AS lowest_marks,
    SUM(marks) AS total_marks
FROM student;

SELECT city, COUNT(*) AS student_count, AVG(marks) AS average_marks
FROM student
GROUP BY city
HAVING AVG(marks) >= 75;

-- ------------------------------------------------------------
-- 5. UPDATE and DELETE examples
-- Uncomment carefully if you want to practise changing data.
-- ------------------------------------------------------------

-- UPDATE student SET marks = 88 WHERE id = 6;
-- DELETE FROM student WHERE id = 7;

-- ------------------------------------------------------------
-- 6. JOINs
-- ------------------------------------------------------------

-- INNER JOIN: only matching rows
SELECT e.emp_name, e.emp_id, d.dept_name
FROM employee AS e
INNER JOIN department AS d
    ON e.dept_id = d.dept_id;

-- LEFT JOIN: all rows from the left table
SELECT e.emp_name, d.dept_name
FROM employee AS e
LEFT JOIN department AS d
    ON e.dept_id = d.dept_id;

-- RIGHT JOIN: all rows from the right table
SELECT e.emp_name, d.dept_name
FROM employee AS e
RIGHT JOIN department AS d
    ON e.dept_id = d.dept_id;

-- CROSS JOIN: every possible combination
SELECT e.emp_name, d.dept_name
FROM employee AS e
CROSS JOIN department AS d;

-- SELF JOIN: employees and their managers
SELECT
    e.emp_name AS employee_name,
    m.emp_name AS manager_name
FROM employee AS e
LEFT JOIN employee AS m
    ON e.manager_id = m.emp_id;

-- ------------------------------------------------------------
-- 7. Subqueries
-- ------------------------------------------------------------

-- Students scoring above the average
SELECT *
FROM student
WHERE marks > (SELECT AVG(marks) FROM student);

-- Student(s) with the highest marks
SELECT *
FROM student
WHERE marks = (SELECT MAX(marks) FROM student);

-- Students whose marks are above 80
SELECT *
FROM student
WHERE marks > 80;

-- ------------------------------------------------------------
-- 8. CASE statement
-- ------------------------------------------------------------

SELECT
    name,
    marks,
    CASE
        WHEN marks >= 75 THEN 'Pass'
        ELSE 'Needs Improvement'
    END AS result
FROM student;

-- ------------------------------------------------------------
-- 9. UNION and UNION ALL
-- ------------------------------------------------------------

-- UNION removes duplicate names
SELECT name AS person_name FROM student
UNION
SELECT emp_name FROM employee;

-- UNION ALL keeps duplicate names
SELECT name AS person_name FROM student
UNION ALL
SELECT emp_name FROM employee;

-- ------------------------------------------------------------
-- 10. VIEW
-- ------------------------------------------------------------

CREATE OR REPLACE VIEW student_info AS
SELECT name, age, city, marks
FROM student;

SELECT * FROM student_info;

-- To remove the view:
-- DROP VIEW student_info;

-- ------------------------------------------------------------
-- 11. INDEX
-- ------------------------------------------------------------

CREATE INDEX idx_student_city
ON student(city);

-- Example query that can benefit from the city index
SELECT *
FROM student
WHERE city = 'Jetpur';

-- To remove the index:
-- DROP INDEX idx_student_city ON student;

-- ------------------------------------------------------------
-- 12. String functions
-- ------------------------------------------------------------

SELECT
    name,
    UPPER(name) AS uppercase_name,
    LOWER(name) AS lowercase_name,
    LENGTH(name) AS name_length,
    CONCAT(name, ' is a student') AS description
FROM student;

SELECT TRIM('   hello SQL   ') AS trimmed_text;
SELECT REPLACE('I love Python', 'Python', 'AI/ML') AS updated_text;

-- ------------------------------------------------------------
-- 13. Date and numeric functions
-- ------------------------------------------------------------

SELECT CURDATE() AS current_date, NOW() AS current_datetime;

SELECT
    ROUND(78.456, 2) AS rounded_value,
    CEIL(45.2) AS ceiling_value,
    FLOOR(45.8) AS floor_value,
    ABS(-100) AS absolute_value,
    MOD(10, 3) AS remainder_value;

-- ------------------------------------------------------------
-- 14. CTE (Common Table Expression)
-- ------------------------------------------------------------

WITH above_average AS (
    SELECT AVG(marks) AS avg_marks
    FROM student
)
SELECT s.name, s.marks
FROM student AS s
CROSS JOIN above_average AS a
WHERE s.marks > a.avg_marks;

-- ------------------------------------------------------------
-- 15. Window functions: ROW_NUMBER, RANK, DENSE_RANK
-- ------------------------------------------------------------

SELECT
    name,
    marks,
    ROW_NUMBER() OVER (ORDER BY marks DESC, id ASC) AS row_num,
    RANK() OVER (ORDER BY marks DESC) AS rank_num,
    DENSE_RANK() OVER (ORDER BY marks DESC) AS dense_rank_num
FROM student;

-- ------------------------------------------------------------
-- 16. PARTITION BY: rank students within each city
-- ------------------------------------------------------------

SELECT
    name,
    city,
    marks,
    ROW_NUMBER() OVER (
        PARTITION BY city
        ORDER BY marks DESC, id ASC
    ) AS city_row_number
FROM student;

-- ------------------------------------------------------------
-- 17. LAG and LEAD
-- ------------------------------------------------------------

SELECT
    name,
    marks,
    LAG(marks) OVER (ORDER BY marks DESC, id ASC) AS previous_marks,
    LEAD(marks) OVER (ORDER BY marks DESC, id ASC) AS next_marks
FROM student;

-- ------------------------------------------------------------
-- 18. NTILE: divide students into three groups
-- ------------------------------------------------------------

SELECT
    name,
    marks,
    NTILE(3) OVER (ORDER BY marks DESC, id ASC) AS marks_group
FROM student;

-- ============================================================
-- End of SQL Learning & Practice Project
-- ============================================================
