-- ============================================
-- Employee Management System
-- Database: office_db
-- ============================================

-- 1. Create Database
CREATE DATABASE IF NOT EXISTS office_db;
USE office_db;

-- ============================================
-- 2. Tables
-- ============================================

-- Departments Table
CREATE TABLE departments (
    dept_id INT AUTO_INCREMENT PRIMARY KEY,
    dept_name VARCHAR(100) NOT NULL UNIQUE
);

-- Employees Table
CREATE TABLE employees (
    emp_id INT AUTO_INCREMENT PRIMARY KEY,
    emp_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    dept_id INT,
    salary DECIMAL(10,2),
    city VARCHAR(50) DEFAULT 'Colombo',
    CONSTRAINT fk_department
        FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

-- Employee Audit Table
CREATE TABLE employee_audit (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    emp_id INT,
    action_type VARCHAR(20),
    action_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    details VARCHAR(255)
);

-- ============================================
-- 3. Triggers
-- ============================================

-- Prevent negative salary
CREATE TRIGGER trg_check_salary_insert
BEFORE INSERT ON employees
FOR EACH ROW
BEGIN
    IF NEW.salary < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Salary cannot be negative';
    END IF;
END;

-- Log INSERT
CREATE TRIGGER trg_employee_insert
AFTER INSERT ON employees
FOR EACH ROW
BEGIN
    INSERT INTO employee_audit(emp_id, action_type, details)
    VALUES (NEW.emp_id, 'INSERT', CONCAT('Employee ', NEW.emp_name, ' added'));
END;

-- Log UPDATE
CREATE TRIGGER trg_employee_update
AFTER UPDATE ON employees
FOR EACH ROW
BEGIN
    INSERT INTO employee_audit(emp_id, action_type, details)
    VALUES (NEW.emp_id, 'UPDATE', 'Employee updated');
END;

-- Log DELETE
CREATE TRIGGER trg_employee_delete
AFTER DELETE ON employees
FOR EACH ROW
BEGIN
    INSERT INTO employee_audit(emp_id, action_type, details)
    VALUES (OLD.emp_id, 'DELETE', 'Employee deleted');
END;

-- ============================================
-- 4. Stored Procedures
-- ============================================

-- Get all employees
CREATE PROCEDURE get_all_employees()
BEGIN
    SELECT e.emp_id, e.emp_name, d.dept_name, e.salary, e.city
    FROM employees e
    LEFT JOIN departments d ON e.dept_id = d.dept_id;
END;

-- Get employee by ID
CREATE PROCEDURE get_employee_by_id(IN empId INT)
BEGIN
    SELECT * FROM employees WHERE emp_id = empId;
END;

-- Count employees by department
CREATE PROCEDURE count_employees_by_dept(
    IN deptId INT,
    OUT empCount INT
)
BEGIN
    SELECT COUNT(*) INTO empCount
    FROM employees WHERE dept_id = deptId;
END;

-- ============================================
-- 5. Sample Data (Testing)
-- ============================================

INSERT INTO departments (dept_name)
VALUES ('IT'), ('HR'), ('Finance');

INSERT INTO employees (emp_name, email, dept_id, salary)
VALUES
('Kamal Perera', 'kamal@abc.com', 1, 80000),
('Nimali Silva', 'nimali@abc.com', 2, 60000);
