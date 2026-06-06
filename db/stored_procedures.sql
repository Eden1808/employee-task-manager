USE TaskManagerDB;
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetEmployeeTaskSummary
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        SELECT
            e.EmployeeID,
            e.FullName,
            d.DepartmentName,

            COUNT(t.TaskID) AS TotalTasks,

            SUM(CASE 
                    WHEN t.Status = 'Pending' THEN 1 
                    ELSE 0 
                END) AS PendingTasks,

            SUM(CASE 
                    WHEN t.Status = 'In Progress' THEN 1 
                    ELSE 0 
                END) AS InProgressTasks,

            SUM(CASE 
                    WHEN t.Status = 'Done' THEN 1 
                    ELSE 0 
                END) AS DoneTasks,

            nearestTask.Title AS NearestUpcomingTaskTitle,
            nearestTask.DueDate AS NearestUpcomingDueDate

        FROM dbo.Employees e

        INNER JOIN dbo.Departments d
            ON e.DepartmentID = d.DepartmentID

        LEFT JOIN dbo.Tasks t
            ON e.EmployeeID = t.AssignedTo

        OUTER APPLY
        (
            SELECT TOP 1
                t2.Title,
                t2.DueDate
            FROM dbo.Tasks t2
            WHERE 
                t2.AssignedTo = e.EmployeeID
                AND t2.Status <> 'Done'
                AND t2.DueDate >= CAST(GETDATE() AS DATE)
            ORDER BY 
                t2.DueDate ASC,
                t2.TaskID ASC
        ) AS nearestTask

        GROUP BY
            e.EmployeeID,
            e.FullName,
            d.DepartmentName,
            nearestTask.Title,
            nearestTask.DueDate

        ORDER BY
            e.EmployeeID;
    END TRY

    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000);

        SET @ErrorMessage = 'Failed to get employee task summary. ' + ERROR_MESSAGE();

        THROW 50001, @ErrorMessage, 1;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetAllTasks
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        SELECT
            t.TaskID,
            t.Title,
            t.Description,
            t.Status,
            t.DueDate,
            t.CreatedAt,
            t.AssignedTo,
            e.FullName AS AssignedEmployeeName,
            d.DepartmentName
        FROM dbo.Tasks t
        LEFT JOIN dbo.Employees e
            ON t.AssignedTo = e.EmployeeID
        LEFT JOIN dbo.Departments d
            ON e.DepartmentID = d.DepartmentID
        ORDER BY
            t.CreatedAt DESC,
            t.TaskID DESC;
    END TRY

    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000);

        SET @ErrorMessage = 'Failed to get all tasks. ' + ERROR_MESSAGE();

        THROW 50002, @ErrorMessage, 1;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetOverdueTasks
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        SELECT
            t.TaskID,
            t.Title,
            t.Description,
            t.Status,
            t.DueDate,
            t.CreatedAt,
            t.AssignedTo,
            e.FullName AS AssignedEmployeeName,
            d.DepartmentName
        FROM dbo.Tasks t
        LEFT JOIN dbo.Employees e
            ON t.AssignedTo = e.EmployeeID
        LEFT JOIN dbo.Departments d
            ON e.DepartmentID = d.DepartmentID
        WHERE
            t.DueDate < CAST(GETDATE() AS DATE)
            AND t.Status <> 'Done'
        ORDER BY
            t.DueDate ASC,
            t.TaskID ASC;
    END TRY

    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000);

        SET @ErrorMessage = 'Failed to get overdue tasks. ' + ERROR_MESSAGE();

        THROW 50003, @ErrorMessage, 1;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_AssignTask
    @TaskID INT,
    @EmployeeID INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS
        (
            SELECT 1
            FROM dbo.Tasks
            WHERE TaskID = @TaskID
        )
        BEGIN
            THROW 50004, 'Task was not found.', 1;
        END;

        IF NOT EXISTS
        (
            SELECT 1
            FROM dbo.Employees
            WHERE EmployeeID = @EmployeeID
        )
        BEGIN
            THROW 50005, 'Employee was not found.', 1;
        END;

        IF EXISTS
        (
            SELECT 1
            FROM dbo.Tasks
            WHERE TaskID = @TaskID
              AND Status = 'Done'
        )
        BEGIN
            THROW 50006, 'Cannot assign a task that is already done.', 1;
        END;

        UPDATE dbo.Tasks
        SET AssignedTo = @EmployeeID
        WHERE TaskID = @TaskID;

        COMMIT TRANSACTION;
    END TRY

    BEGIN CATCH
        IF @@TRANCOUNT > 0
        BEGIN
            ROLLBACK TRANSACTION;
        END;

        DECLARE @ErrorMessage NVARCHAR(4000);

        SET @ErrorMessage = 'Failed to assign task. ' + ERROR_MESSAGE();

        THROW 50007, @ErrorMessage, 1;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_UpdateTaskStatus
    @TaskID INT,
    @NewStatus NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        DECLARE @CurrentStatus NVARCHAR(20);

        IF @NewStatus NOT IN ('Pending', 'In Progress', 'Done')
        BEGIN
            THROW 50008, 'Invalid status. Allowed values are: Pending, In Progress, Done.', 1;
        END;

        SELECT @CurrentStatus = Status
        FROM dbo.Tasks
        WHERE TaskID = @TaskID;

        IF @CurrentStatus IS NULL
        BEGIN
            THROW 50009, 'Task was not found.', 1;
        END;

        IF @CurrentStatus = @NewStatus
        BEGIN
            THROW 50010, 'Task is already in the requested status.', 1;
        END;

        IF NOT
        (
            (@CurrentStatus = 'Pending' AND @NewStatus = 'In Progress')
            OR
            (@CurrentStatus = 'In Progress' AND @NewStatus = 'Done')
        )
        BEGIN
            THROW 50011, 'Invalid status transition. Allowed transitions are: Pending to In Progress, and In Progress to Done.', 1;
        END;

        UPDATE dbo.Tasks
        SET Status = @NewStatus
        WHERE TaskID = @TaskID;
    END TRY

    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000);

        SET @ErrorMessage = 'Failed to update task status. ' + ERROR_MESSAGE();

        THROW 50012, @ErrorMessage, 1;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_RebalanceTasks
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @EmployeeID INT;
        DECLARE @DepartmentID INT;
        DECLARE @OpenTaskCount INT;
        DECLARE @ExcessTasks INT;
        DECLARE @TaskID INT;
        DECLARE @TargetEmployeeID INT;

        DECLARE overloadedEmployeesCursor CURSOR LOCAL FAST_FORWARD FOR
            SELECT
                e.EmployeeID,
                e.DepartmentID,
                COUNT(t.TaskID) AS OpenTaskCount
            FROM dbo.Employees e
            INNER JOIN dbo.Tasks t
                ON e.EmployeeID = t.AssignedTo
            WHERE t.Status IN ('Pending', 'In Progress')
            GROUP BY
                e.EmployeeID,
                e.DepartmentID
            HAVING COUNT(t.TaskID) > 3;

        OPEN overloadedEmployeesCursor;

        FETCH NEXT FROM overloadedEmployeesCursor
        INTO @EmployeeID, @DepartmentID, @OpenTaskCount;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            SET @ExcessTasks = @OpenTaskCount - 3;

            WHILE @ExcessTasks > 0
            BEGIN
                SET @TargetEmployeeID = NULL;
                SET @TaskID = NULL;

                SELECT TOP 1
                    @TargetEmployeeID = e.EmployeeID
                FROM dbo.Employees e
                LEFT JOIN dbo.Tasks t
                    ON e.EmployeeID = t.AssignedTo
                    AND t.Status IN ('Pending', 'In Progress')
                WHERE
                    e.DepartmentID = @DepartmentID
                    AND e.EmployeeID <> @EmployeeID
                GROUP BY
                    e.EmployeeID
                ORDER BY
                    COUNT(t.TaskID) ASC,
                    e.EmployeeID ASC;

                IF @TargetEmployeeID IS NULL
                BEGIN
                    THROW 50013, 'No available employee found in the same department for rebalancing.', 1;
                END;

                SELECT TOP 1
                    @TaskID = TaskID
                FROM dbo.Tasks
                WHERE
                    AssignedTo = @EmployeeID
                    AND Status IN ('Pending', 'In Progress')
                ORDER BY
                    DueDate DESC,
                    TaskID DESC;

                IF @TaskID IS NULL
                BEGIN
                    THROW 50014, 'No open task found to rebalance.', 1;
                END;

                UPDATE dbo.Tasks
                SET AssignedTo = @TargetEmployeeID
                WHERE TaskID = @TaskID;

                SET @ExcessTasks = @ExcessTasks - 1;
            END;

            FETCH NEXT FROM overloadedEmployeesCursor
            INTO @EmployeeID, @DepartmentID, @OpenTaskCount;
        END;

        CLOSE overloadedEmployeesCursor;
        DEALLOCATE overloadedEmployeesCursor;

        COMMIT TRANSACTION;
    END TRY

    BEGIN CATCH
        IF CURSOR_STATUS('local', 'overloadedEmployeesCursor') >= -1
        BEGIN
            CLOSE overloadedEmployeesCursor;
            DEALLOCATE overloadedEmployeesCursor;
        END;

        IF @@TRANCOUNT > 0
        BEGIN
            ROLLBACK TRANSACTION;
        END;

        DECLARE @ErrorMessage NVARCHAR(4000);

        SET @ErrorMessage = 'Failed to rebalance tasks. ' + ERROR_MESSAGE();

        THROW 50015, @ErrorMessage, 1;
    END CATCH
END;
GO