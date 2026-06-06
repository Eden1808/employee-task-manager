USE TaskManagerDB;
GO

INSERT INTO Departments (DepartmentName)
VALUES
('Engineering'),
('Human Resources'),
('Finance');
GO

INSERT INTO Employees (FullName, Email, DepartmentID)
VALUES
('John Smith', 'john.smith@company.com', 1),
('Emma Johnson', 'emma.johnson@company.com', 1),
('Michael Brown', 'michael.brown@company.com', 2),
('Sarah Davis', 'sarah.davis@company.com', 2),
('David Wilson', 'david.wilson@company.com', 3),
('Olivia Taylor', 'olivia.taylor@company.com', 3);
GO

INSERT INTO Tasks
(
    Title,
    Description,
    AssignedTo,
    Status,
    DueDate
)
VALUES
('Fix Login Bug',
 'Resolve authentication issue',
 1,
 'Pending',
 DATEADD(DAY,-2,GETDATE())),

('Implement Dashboard',
 'Create dashboard page',
 1,
 'In Progress',
 DATEADD(DAY,5,GETDATE())),

('Write API Documentation',
 'Document REST API',
 1,
 'Pending',
 DATEADD(DAY,2,GETDATE())),

('Database Optimization',
 'Improve SQL performance',
 1,
 'Pending',
 DATEADD(DAY,7,GETDATE())),

('Prepare Payroll',
 'Monthly payroll process',
 2,
 'Done',
 DATEADD(DAY,-10,GETDATE())),

('Employee Onboarding',
 'Prepare onboarding materials',
 3,
 'In Progress',
 DATEADD(DAY,4,GETDATE())),

('Recruitment Campaign',
 'Open new positions',
 4,
 'Pending',
 DATEADD(DAY,-1,GETDATE())),

('Budget Review',
 'Review department budget',
 5,
 'Done',
 DATEADD(DAY,-5,GETDATE())),

('Financial Forecast',
 'Prepare Q4 forecast',
 6,
 'Pending',
 DATEADD(DAY,10,GETDATE())),

('Expense Audit',
 'Audit company expenses',
 6,
 'In Progress',
 DATEADD(DAY,-3,GETDATE()));
GO