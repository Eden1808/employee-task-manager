IF DB_ID('TaskManagerDB') IS NULL
BEGIN
    CREATE DATABASE TaskManagerDB;
END
GO

USE TaskManagerDB;
GO

IF OBJECT_ID('dbo.Tasks', 'U') IS NOT NULL
BEGIN
    DROP TABLE dbo.Tasks;
END
GO

IF OBJECT_ID('dbo.Employees', 'U') IS NOT NULL
BEGIN
    DROP TABLE dbo.Employees;
END
GO

IF OBJECT_ID('dbo.Departments', 'U') IS NOT NULL
BEGIN
    DROP TABLE dbo.Departments;
END
GO

CREATE TABLE dbo.Departments
(
    DepartmentID INT IDENTITY(1,1) NOT NULL,
    DepartmentName NVARCHAR(100) NOT NULL,

    CONSTRAINT PK_Departments PRIMARY KEY (DepartmentID),
    CONSTRAINT UQ_Departments_DepartmentName UNIQUE (DepartmentName)
);
GO

CREATE TABLE dbo.Employees
(
    EmployeeID INT IDENTITY(1,1) NOT NULL,
    FullName NVARCHAR(150) NOT NULL,
    Email NVARCHAR(255) NOT NULL,
    DepartmentID INT NOT NULL,
    CreatedAt DATETIME2 NOT NULL 
        CONSTRAINT DF_Employees_CreatedAt DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_Employees PRIMARY KEY (EmployeeID),
    CONSTRAINT UQ_Employees_Email UNIQUE (Email),

    CONSTRAINT FK_Employees_Departments
        FOREIGN KEY (DepartmentID)
        REFERENCES dbo.Departments(DepartmentID)
);
GO

CREATE TABLE dbo.Tasks
(
    TaskID INT IDENTITY(1,1) NOT NULL,
    Title NVARCHAR(200) NOT NULL,
    Description NVARCHAR(MAX) NULL,
    AssignedTo INT NULL,
    Status NVARCHAR(20) NOT NULL 
        CONSTRAINT DF_Tasks_Status DEFAULT 'Pending',
    DueDate DATE NOT NULL,
    CreatedAt DATETIME2 NOT NULL 
        CONSTRAINT DF_Tasks_CreatedAt DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_Tasks PRIMARY KEY (TaskID),

    CONSTRAINT FK_Tasks_Employees
        FOREIGN KEY (AssignedTo)
        REFERENCES dbo.Employees(EmployeeID),

    CONSTRAINT CK_Tasks_Status
        CHECK (Status IN ('Pending', 'In Progress', 'Done'))
);
GO