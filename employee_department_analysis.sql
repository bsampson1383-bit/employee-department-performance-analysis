-- =================================================
-- PROJECT 2: EMPLOYEE & DEPARTMENT PERFORMANCE
-- =================================================
-- Analyst: Brittney Sampson
-- Database: PostgreSQL
-- Platform: DB Fiddle
--
-- Project Objective:
-- Analyze employee performance, department workload,
-- project assignments, and attendance.
--
-- SQL Skills:
-- SELECT, WHERE, GROUP BY, HAVING, JOIN,
-- CASE WHEN, CTEs, Window Functions,
-- RANK, LAG, LEAD, SUM, COUNT, AVG.
-- =================================================
-- =================================================
-- BUSINESS QUESTION 1:
-- How many employees work in each department?
-- =================================================

SELECT
    d.DepartmentName,
    COUNT(e.EmployeeID) AS TotalEmployees
FROM Departments d
LEFT JOIN Employees e
    ON d.DepartmentID = e.DepartmentID
GROUP BY d.DepartmentName
ORDER BY TotalEmployees DESC;

-- =================================================
-- BUSINESS QUESTION 2:
-- What is the average salary for each department?
-- =================================================

SELECT
    d.DepartmentName,
    ROUND(AVG(e.Salary), 2) AS AverageSalary
FROM Departments d
INNER JOIN Employees e
    ON d.DepartmentID = e.DepartmentID
GROUP BY d.DepartmentName
ORDER BY AverageSalary DESC;
-- =================================================
-- BUSINESS QUESTION 3:
-- Which employees completed the most project hours?
-- =================================================

SELECT
    e.Name,
    SUM(p.HoursWorked) AS TotalProjectHours
FROM Employees e
INNER JOIN Projects p
    ON e.EmployeeID = p.EmployeeID
GROUP BY e.EmployeeID, e.Name
ORDER BY TotalProjectHours DESC;
-- =================================================
-- BUSINESS QUESTION 4:
-- Which employees have no assigned projects?
-- =================================================

SELECT
    e.Name,
    p.ProjectName
FROM Employees e
LEFT JOIN Projects p
    ON e.EmployeeID = p.EmployeeID
WHERE p.ProjectID IS NULL;
-- =================================================
-- BUSINESS QUESTION 5:
-- Which department has the highest project workload?
-- =================================================

SELECT
    d.DepartmentName,
    COALESCE(SUM(p.HoursWorked), 0) AS DepartmentHours
FROM Departments d
LEFT JOIN Employees e
    ON d.DepartmentID = e.DepartmentID
LEFT JOIN Projects p
    ON e.EmployeeID = p.EmployeeID
GROUP BY d.DepartmentName
ORDER BY DepartmentHours DESC;
-- =================================================
-- BUSINESS QUESTION 6:
-- How do employees rank within their departments?
-- =================================================

SELECT
    d.DepartmentName,
    e.Name,
    COALESCE(SUM(p.HoursWorked), 0) AS TotalHours,
    RANK() OVER (
        PARTITION BY d.DepartmentName
        ORDER BY COALESCE(SUM(p.HoursWorked), 0) DESC
    ) AS DepartmentRank
FROM Employees e
JOIN Departments d
    ON e.DepartmentID = d.DepartmentID
LEFT JOIN Projects p
    ON e.EmployeeID = p.EmployeeID
GROUP BY
    d.DepartmentName,
    e.EmployeeID,
    e.Name
ORDER BY
    d.DepartmentName,
    DepartmentRank;
-- =================================================
-- BUSINESS QUESTION 7:
-- How do employee project hours compare?
-- =================================================

WITH EmployeeHours AS (
    SELECT
        d.DepartmentName,
        e.Name,
        COALESCE(SUM(p.HoursWorked), 0) AS TotalHours
    FROM Employees e
    JOIN Departments d
        ON e.DepartmentID = d.DepartmentID
    LEFT JOIN Projects p
        ON e.EmployeeID = p.EmployeeID
    GROUP BY
        d.DepartmentName,
        e.EmployeeID,
        e.Name
)
SELECT
    DepartmentName,
    Name,
    TotalHours,
    LAG(TotalHours) OVER (
        PARTITION BY DepartmentName
        ORDER BY TotalHours DESC
    ) AS PreviousHours
FROM EmployeeHours
ORDER BY DepartmentName, TotalHours DESC;
-- =================================================
-- BUSINESS QUESTION 8:
-- What is the attendance breakdown?
-- =================================================

SELECT
    Status,
    COUNT(*) AS TotalRecords,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS AttendancePercentage
FROM Attendance
GROUP BY Status
ORDER BY AttendancePercentage DESC;
-- =================================================
-- BUSINESS QUESTION 9:
-- Which departments have more than one employee?
-- =================================================

SELECT
    d.DepartmentName,
    COUNT(e.EmployeeID) AS TotalEmployees
FROM Departments d
LEFT JOIN Employees e
    ON d.DepartmentID = e.DepartmentID
GROUP BY d.DepartmentName
HAVING COUNT(e.EmployeeID) > 1
ORDER BY TotalEmployees DESC;
-- =================================================
-- BUSINESS QUESTION 10:
-- What are the highest and lowest salaries
-- in each department?
-- =================================================

SELECT
    d.DepartmentName,
    MAX(e.Salary) AS HighestSalary,
    MIN(e.Salary) AS LowestSalary
FROM Departments d
INNER JOIN Employees e
    ON d.DepartmentID = e.DepartmentID
GROUP BY d.DepartmentName
ORDER BY HighestSalary DESC;
-- =================================================
-- BUSINESS QUESTION 11:
-- What is the total salary expenditure by department?
-- =================================================

SELECT
    d.DepartmentName,
    SUM(e.Salary) AS TotalSalaryExpenditure
FROM Departments d
INNER JOIN Employees e
    ON d.DepartmentID = e.DepartmentID
GROUP BY d.DepartmentName
ORDER BY TotalSalaryExpenditure DESC;
-- =================================================
-- BUSINESS QUESTION 12:
-- How many projects has each employee been assigned?
-- =================================================

SELECT
    e.Name,
    COUNT(p.ProjectID) AS TotalProjects
FROM Employees e
LEFT JOIN Projects p
    ON e.EmployeeID = p.EmployeeID
GROUP BY
    e.EmployeeID,
    e.Name
ORDER BY TotalProjects DESC;

-- =================================================
-- PROJECT CONCLUSION
-- =================================================
-- This project analyzed employee performance,
-- department workload, project assignments,
-- salary distribution, and attendance.
--
-- Key SQL techniques used:
-- JOINs, aggregate functions, GROUP BY,
-- HAVING, CASE WHEN, CTEs, and window functions.
--
-- The analysis helped identify workload differences,
-- employee project assignments, salary patterns,
-- and attendance trends across departments.
-- =================================================