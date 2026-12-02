USE practice;

-- Exercise 1.1: Insert a single record
CREATE TABLE IF NOT EXISTS Staff (
    StaffID   VARCHAR(10) PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName  VARCHAR(50) NOT NULL,
    Position  VARCHAR(50),
    Salary    DECIMAL(10,2),
    DOB       DATE
);

INSERT INTO Staff (StaffID, FirstName, LastName, Position, Salary, DOB)
VALUES ('S001', 'John', 'Smith', 'Manager', 45000, '1980-05-15');

-- Exercise 1.2: Insert multiple records
INSERT INTO Staff (StaffID, FirstName, LastName, Position, Salary, DOB)
VALUES
('S002', 'Sarah',   'Johnson', 'Analyst',   32000, '1990-03-12'),
('S003', 'Michael', 'Brown',   'Developer', 42000, '1988-11-02'),
('S004', 'Emily',   'Davis',   'Analyst',   30000, '1992-07-25'),
('S005', 'David',   'Wilson',  'Developer', 48000, '1985-01-30'),
('S006', 'Anna',    'Lee',     'Trainee',   22000, '1999-09-09');

SELECT * FROM Staff;

-- Exercise 1.3: Insert with NULL values
INSERT INTO Staff (StaffID, FirstName, LastName, Position, Salary, DOB)
VALUES ('S007', 'Peter', 'Miller', 'Developer', NULL, '1995-04-18');

-- Exercise 1.4: Insert with different column order
INSERT INTO Staff (LastName, StaffID, FirstName, Position, Salary, DOB)
VALUES ('Thompson', 'S008', 'Jessica', 'Supervisor', 38000, '1991-06-20');

SELECT * FROM Staff;

-- Exercise 1.5: Bulk insert with INSERT ... SELECT
CREATE TABLE HighEarners (
    StaffID   VARCHAR(10) PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName  VARCHAR(50) NOT NULL,
    Position  VARCHAR(50),
    Salary    DECIMAL(10,2),
    DOB       DATE
);

INSERT INTO HighEarners (StaffID, FirstName, LastName, Position, Salary, DOB)
SELECT StaffID, FirstName, LastName, Position, Salary, DOB
FROM Staff
WHERE Salary >= 35000;

SELECT * FROM HighEarners;

-- Exercise 1.6: Insert with DEFAULT values
CREATE TABLE Product (
    ProductID   INT AUTO_INCREMENT PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL,
    Category    VARCHAR(50)   DEFAULT 'General',
    Price       DECIMAL(10,2) DEFAULT 0.00,
    Stock       INT           DEFAULT 0,
    CreatedAt   TIMESTAMP     DEFAULT CURRENT_TIMESTAMP
);

-- With all optional columns specified
INSERT INTO Product (ProductName, Category, Price, Stock)
VALUES ('Laptop', 'Electronics', 1200.00, 10);

-- Without optional columns (defaults are used)
INSERT INTO Product (ProductName)
VALUES ('Notebook');

-- With only some optional columns
INSERT INTO Product (ProductName, Price)
VALUES ('Pen', 1.50);

SELECT * FROM Product;

-- Exercise 1.7: Prevent duplicate inserts
-- Method 1: INSERT IGNORE (skips the duplicate, no error)
INSERT IGNORE INTO Staff (StaffID, FirstName, LastName, Position, Salary, DOB)
VALUES ('S001', 'John', 'Smith', 'Manager', 45000, '1980-05-15');

-- Method 2: ON DUPLICATE KEY UPDATE (updates the existing row instead)
INSERT INTO Staff (StaffID, FirstName, LastName, Position, Salary, DOB)
VALUES ('S001', 'John', 'Smith', 'Manager', 45000, '1980-05-15')
ON DUPLICATE KEY UPDATE Position = 'Manager';

-- Method 3: WHERE NOT EXISTS (inserts only if the ID isn't there yet)
INSERT INTO Staff (StaffID, FirstName, LastName, Position, Salary, DOB)
SELECT 'S009', 'Omar', 'Khan', 'Developer', 40000, '1993-02-14'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM Staff WHERE StaffID = 'S009');

SELECT * FROM Staff;

-- Exercise 1.8: Multi-table insert (related records)
CREATE TABLE Department (
    DeptID   INT AUTO_INCREMENT PRIMARY KEY,
    DeptName VARCHAR(50) NOT NULL UNIQUE
);

INSERT INTO Department (DeptName)
VALUES ('IT'), ('HR'), ('Finance'), ('Support');

-- Link Staff to Department with a foreign key
ALTER TABLE Staff ADD COLUMN DeptID INT;
ALTER TABLE Staff
ADD CONSTRAINT fk_staff_dept FOREIGN KEY (DeptID) REFERENCES Department(DeptID);

-- Insert a staff member into an existing department (DeptID 1 = IT)
INSERT INTO Staff (StaffID, FirstName, LastName, Position, Salary, DOB, DeptID)
VALUES ('S010', 'Laura', 'Garcia', 'Analyst', 34000, '1994-08-08', 1);

SELECT * FROM Department;
SELECT * FROM Staff;
-- This should give Error 1452 (department 99 doesn't exist)
INSERT INTO Staff (StaffID, FirstName, LastName, Position, Salary, DOB, DeptID)
VALUES ('S099', 'Test', 'User', 'Analyst', 30000, '1990-01-01', 99);

-- Exercise 1.9: Conditional insert based on business logic
-- Rule: only insert if salary is between 20000 and 100000

-- Valid salary (45000): inserted
INSERT INTO Staff (StaffID, FirstName, LastName, Position, Salary, DOB, DeptID)
SELECT 'S011', 'Ali', 'Rahman', 'Developer', 45000, '1996-01-10', 1
FROM DUAL
WHERE 45000 BETWEEN 20000 AND 100000;

-- Invalid salary (150000): rejected, 0 rows affected
INSERT INTO Staff (StaffID, FirstName, LastName, Position, Salary, DOB, DeptID)
SELECT 'S012', 'Zara', 'Ahmed', 'Developer', 150000, '1997-02-20', 1
FROM DUAL
WHERE 150000 BETWEEN 20000 AND 100000;

SELECT * FROM Staff;

-- Exercise 1.10: Single vs bulk insert
CREATE TABLE PerfTest (
    ID   INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(50)
);

-- Approach 1: single inserts (5 separate statements)
INSERT INTO PerfTest (Name) VALUES ('Single 1');
INSERT INTO PerfTest (Name) VALUES ('Single 2');
INSERT INTO PerfTest (Name) VALUES ('Single 3');
INSERT INTO PerfTest (Name) VALUES ('Single 4');
INSERT INTO PerfTest (Name) VALUES ('Single 5');

-- Approach 2: one bulk insert (5 rows in 1 statement)
INSERT INTO PerfTest (Name)
VALUES ('Bulk 1'), ('Bulk 2'), ('Bulk 3'), ('Bulk 4'), ('Bulk 5');

SELECT * FROM PerfTest;

-- Exercise 2.1: Update a single column
UPDATE Staff
SET Salary = 50000
WHERE StaffID = 'S001';

-- Exercise 2.2: Update multiple columns
UPDATE Staff
SET Position = 'Senior Analyst', Salary = 35000
WHERE FirstName = 'Sarah' AND LastName = 'Johnson';

SELECT * FROM Staff;
SET SQL_SAFE_UPDATES = 0;

-- Exercise 2.3: Update with calculation (10% raise for analysts)
UPDATE Staff
SET Salary = Salary * 1.10
WHERE Position = 'Analyst';

SELECT * FROM Staff;

-- Exercise 2.4: Update with CASE (different raises by position)
UPDATE Staff
SET Salary = CASE Position
    WHEN 'Manager'   THEN Salary * 1.15
    WHEN 'Analyst'   THEN Salary * 1.10
    WHEN 'Developer' THEN Salary * 1.08
    ELSE Salary * 1.05
END;

SELECT * FROM Staff;

-- Exercise 2.5: Fill NULL values
UPDATE Staff
SET Salary = 25000
WHERE Salary IS NULL;

SELECT * FROM Staff;

-- Exercise 3.1: Delete a single record
DELETE FROM Staff WHERE StaffID = 'S007';

-- Exercise 3.2: Delete multiple records (all trainees)
DELETE FROM Staff WHERE Position = 'Trainee';

-- Exercise 3.3: Delete with complex condition
DELETE FROM Staff WHERE Position = 'Analyst' AND Salary < 30000;

SELECT * FROM Staff;

-- Exercise 3.4: Soft delete (mark developers inactive instead of deleting)
ALTER TABLE Staff ADD COLUMN IsActive BOOLEAN DEFAULT TRUE;

UPDATE Staff
SET IsActive = FALSE
WHERE Position = 'Developer';

SELECT StaffID, FirstName, Position, IsActive FROM Staff;

-- Exercise 4.1: Simple transaction (transfer 5000 salary)
START TRANSACTION;

UPDATE Staff SET Salary = Salary - 5000 WHERE StaffID = 'S001';
UPDATE Staff SET Salary = Salary + 5000 WHERE StaffID = 'S003';

COMMIT;

SELECT StaffID, FirstName, Salary FROM Staff WHERE StaffID IN ('S001', 'S003');

-- Exercise 4.2: Transaction with rollback
START TRANSACTION;

UPDATE Staff SET Salary = 0 WHERE StaffID IN ('S001', 'S002', 'S003');
SELECT StaffID, FirstName, Salary FROM Staff WHERE StaffID IN ('S001', 'S002', 'S003');  -- shows 0

ROLLBACK;

SELECT StaffID, FirstName, Salary FROM Staff WHERE StaffID IN ('S001', 'S002', 'S003');  -- original salaries are back

-- Exercise 4.3: Transaction with error handling
DELIMITER $$

CREATE PROCEDURE AddStaffSafely()
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Error occurred - all inserts rolled back' AS Result;
    END;

    START TRANSACTION;

    INSERT INTO Staff (StaffID, FirstName, LastName, Position, Salary, DOB)
    VALUES ('S013', 'Nina', 'Clark', 'Analyst', 31000, '1995-05-05');

    INSERT INTO Staff (StaffID, FirstName, LastName, Position, Salary, DOB)
    VALUES ('S014', 'Sam', 'Hill', 'Developer', 41000, '1994-06-06');

    -- This one fails (S001 already exists), so everything above is undone
    INSERT INTO Staff (StaffID, FirstName, LastName, Position, Salary, DOB)
    VALUES ('S001', 'Duplicate', 'Person', 'Manager', 50000, '1980-01-01');

    COMMIT;
    SELECT 'All inserts committed' AS Result;
END$$

DELIMITER ;

CALL AddStaffSafely();

SELECT * FROM Staff WHERE StaffID IN ('S013', 'S014');

-- Exercise 5.1: Promotion (Sarah to Senior Developer + 25% raise)
START TRANSACTION;

UPDATE Staff
SET Position = 'Senior Developer',
    Salary   = Salary * 1.25
WHERE StaffID = 'S002';

COMMIT;

SELECT StaffID, FirstName, Position, Salary FROM Staff WHERE StaffID = 'S002';

-- Exercise 5.2: New department - add 3 staff to Support
START TRANSACTION;

INSERT INTO Staff (StaffID, FirstName, LastName, Position, Salary, DOB, DeptID)
VALUES
('S015', 'Hana',  'Ito',    'Support Agent', 28000, '1998-03-03',
    (SELECT DeptID FROM Department WHERE DeptName = 'Support')),
('S016', 'Carlos','Diaz',   'Support Agent', 28500, '1997-07-07',
    (SELECT DeptID FROM Department WHERE DeptName = 'Support')),
('S017', 'Mia',   'Novak',  'Support Lead',  34000, '1993-12-12',
    (SELECT DeptID FROM Department WHERE DeptName = 'Support'));

COMMIT;

SELECT s.StaffID, s.FirstName, s.Position, d.DeptName
FROM Staff s
JOIN Department d ON s.DeptID = d.DeptID
WHERE d.DeptName = 'Support';

-- Exercise 5.3: Annual review - raises by position, then remove trainees
INSERT INTO Staff (StaffID, FirstName, LastName, Position, Salary, DOB)
VALUES ('S018', 'Tom', 'Baker', 'Trainee', 20000, '2001-01-01');

SET SQL_SAFE_UPDATES = 0;

START TRANSACTION;

UPDATE Staff
SET Salary = CASE Position
    WHEN 'Manager'   THEN Salary * 1.10
    WHEN 'Analyst'   THEN Salary * 1.08
    WHEN 'Developer' THEN Salary * 1.06
    ELSE Salary * 1.03
END;

DELETE FROM Staff WHERE Position = 'Trainee';

COMMIT;

SELECT * FROM Staff;

-- Challenge 1: Salary budget constraint (max 60000 for 2 developers)
START TRANSACTION;

INSERT INTO Staff (StaffID, FirstName, LastName, Position, Salary, DOB)
VALUES
('S019', 'Reza',  'Karimi', 'Developer', 30000, '1999-04-04'),
('S020', 'Lina',  'Moore',  'Developer', 30000, '2000-08-08');

-- Check the total of the 2 new salaries
SELECT SUM(Salary) AS NewHiresTotal
FROM Staff
WHERE StaffID IN ('S019', 'S020');

-- If NewHiresTotal is 60000 or less, keep it:
COMMIT;
-- If it was more than 60000, run ROLLBACK; instead of COMMIT;

-- Challenge 2: Balance skill levels
DELIMITER $$

CREATE TRIGGER trg_protect_min_staff
BEFORE DELETE ON Staff
FOR EACH ROW
BEGIN
    IF OLD.Position = 'Manager'
       AND (SELECT COUNT(*) FROM Staff WHERE Position = 'Manager') <= 1 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot delete: at least 1 Manager is required';
    END IF;

    IF OLD.Position = 'Analyst'
       AND (SELECT COUNT(*) FROM Staff WHERE Position = 'Analyst') <= 2 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot delete: at least 2 Analysts are required';
    END IF;

    IF OLD.Position = 'Developer'
       AND (SELECT COUNT(*) FROM Staff WHERE Position = 'Developer') <= 2 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot delete: at least 2 Developers are required';
    END IF;
END$$

DELIMITER ;

DELETE FROM Staff WHERE StaffID = 'S001';  -- John, the only Manager
DELETE FROM Staff WHERE StaffID = 'S004';  -- Emily, only 2 Analysts left

-- Challenge 3: Audit trail for salary changes
CREATE TABLE SalaryAudit (
    AuditID   INT AUTO_INCREMENT PRIMARY KEY,
    StaffID   VARCHAR(10),
    OldSalary DECIMAL(10,2),
    NewSalary DECIMAL(10,2),
    ChangedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ChangedBy VARCHAR(100)
);

DELIMITER $$

CREATE TRIGGER trg_salary_audit
AFTER UPDATE ON Staff
FOR EACH ROW
BEGIN
    IF NOT (OLD.Salary <=> NEW.Salary) THEN
        INSERT INTO SalaryAudit (StaffID, OldSalary, NewSalary, ChangedBy)
        VALUES (OLD.StaffID, OLD.Salary, NEW.Salary, USER());
    END IF;
END$$

DELIMITER ;

-- Test it
UPDATE Staff SET Salary = Salary + 1000 WHERE StaffID = 'S004';
UPDATE Staff SET Salary = Salary + 2000 WHERE StaffID = 'S005';

SELECT * FROM SalaryAudit;