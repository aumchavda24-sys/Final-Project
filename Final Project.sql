-- ==========================================
-- 1. CREATE DATABASE
-- ==========================================
CREATE DATABASE IF NOT EXISTS UniversityCourseManagement;
USE UniversityCourseManagement;

-- ==========================================
-- 2. CREATE TABLES
-- ==========================================

-- 1. Departments Table
CREATE TABLE Departments (
    DepartmentID INT PRIMARY KEY,
    DepartmentName VARCHAR(100) NOT NULL UNIQUE
);

-- 2. Students Table
CREATE TABLE Students (
    StudentID INT PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    BirthDate DATE NOT NULL,
    EnrollmentDate DATE NOT NULL
);

-- 3. Courses Table
CREATE TABLE Courses (
    CourseID INT PRIMARY KEY,
    CourseName VARCHAR(100) NOT NULL,
    DepartmentID INT NOT NULL,
    Credits INT NOT NULL CHECK (Credits > 0),
    CONSTRAINT fk_courses_department
        FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- 4. Instructors Table
CREATE TABLE Instructors (
    InstructorID INT PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    DepartmentID INT NOT NULL,
    CONSTRAINT fk_instructors_department
        FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- 5. Enrollments Table
CREATE TABLE Enrollments (
    EnrollmentID INT PRIMARY KEY,
    StudentID INT NOT NULL,
    CourseID INT NOT NULL,
    EnrollmentDate DATE NOT NULL,
    CONSTRAINT fk_enrollments_student
        FOREIGN KEY (StudentID) REFERENCES Students(StudentID)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_enrollments_course
        FOREIGN KEY (CourseID) REFERENCES Courses(CourseID)
        ON UPDATE CASCADE ON DELETE CASCADE
);

-- ==========================================
-- 3. INSERT SAMPLE DATA
-- ==========================================

INSERT INTO Departments (DepartmentID, DepartmentName) VALUES
(1, 'Computer Science'),
(2, 'Mathematics');

INSERT INTO Students (StudentID, FirstName, LastName, Email, BirthDate, EnrollmentDate) VALUES
(1, 'John', 'Doe', 'john.doe@email.com', '2000-01-15', '2022-08-01'),
(2, 'Jane', 'Smith', 'jane.smith@email.com', '1999-05-25', '2021-08-01');

INSERT INTO Courses (CourseID, CourseName, DepartmentID, Credits) VALUES
(101, 'Introduction to SQL', 1, 3),
(102, 'Data Structures', 2, 4);

INSERT INTO Instructors (InstructorID, FirstName, LastName, Email, DepartmentID) VALUES
(1, 'Alice', 'Johnson', 'alice.johnson@univ.com', 1),
(2, 'Bob', 'Lee', 'bob.lee@univ.com', 2);

INSERT INTO Enrollments (EnrollmentID, StudentID, CourseID, EnrollmentDate) VALUES
(1, 1, 101, '2022-08-01'),
(2, 2, 102, '2021-08-01');

-- ==========================================
-- 4. SAMPLE QUERIES (CRUD, JOINS, SUBQUERIES, FUNCTIONS)
-- ==========================================

-- READ & JOIN: Student enrollment details with course and department info
SELECT 
    s.StudentID,
    CONCAT(s.FirstName, ' ', s.LastName) AS FullName,
    c.CourseName,
    d.DepartmentName,
    c.Credits,
    e.EnrollmentDate
FROM Enrollments e
JOIN Students s ON e.StudentID = s.StudentID
JOIN Courses c ON e.CourseID = c.CourseID
JOIN Departments d ON c.DepartmentID = d.DepartmentID;

-- STRING & DATE MANIPULATION: Age & formatted student info
SELECT 
    StudentID,
    UPPER(LastName) AS LastName_Upper,
    Email,
    TIMESTAMPDIFF(YEAR, BirthDate, CURDATE()) AS ApproxAge,
    DATE_FORMAT(EnrollmentDate, '%M %d, %Y') AS FormattedEnrollmentDate
FROM Students;

-- CONDITIONAL LOGIC (CASE): Categorize courses by credit load
SELECT 
    CourseID,
    CourseName,
    Credits,
    CASE 
        WHEN Credits >= 4 THEN 'Heavy Load'
        WHEN Credits = 3 THEN 'Standard Load'
        ELSE 'Light Load'
    END AS CreditCategory
FROM Courses;

-- SUBQUERY & AGGREGATION: Courses with above-average credits
SELECT CourseID, CourseName, Credits
FROM Courses
WHERE Credits > (SELECT AVG(Credits) FROM Courses);

-- WINDOW FUNCTION: Rank courses by credits within each department
SELECT 
    CourseID,
    CourseName,
    DepartmentID,
    Credits,
    RANK() OVER (PARTITION BY DepartmentID ORDER BY Credits DESC) AS CreditRankInDept
FROM Courses;

-- UPDATE & DELETE (CRUD examples)
-- UPDATE Courses SET Credits = 4 WHERE CourseID = 101;
-- DELETE FROM Enrollments WHERE EnrollmentID = 2;