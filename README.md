# Employee Task Manager - Junior Full Stack Home Assignment

A simple internal employee task management system built with:

- Microsoft SQL Server
- Node.js
- Express
- React
- Vite

The project includes a database schema, seed data, stored procedures, a lightweight API, and a single React summary page.

---

## Project Structure

```text
TaskManagerHomeAssignment/
│
├── db/
│   ├── schema.sql
│   ├── seed.sql
│   └── stored_procedures.sql
│
├── server/
│   ├── src/
│   │   ├── app.js
│   │   ├── db.js
│   │   └── routes/
│   │       ├── employees.routes.js
│   │       └── tasks.routes.js
│   ├── .env.example
│   ├── package.json
│   └── package-lock.json
│
├── client/
│   ├── src/
│   │   ├── App.jsx
│   │   ├── App.css
│   │   ├── api.js
│   │   └── index.css
│   ├── package.json
│   └── package-lock.json
│
├── .gitignore
└── README.md
```

---

## Database Setup

This project uses Microsoft SQL Server.

### 1. Create the database and tables

Open SQL Server Management Studio and run:

```text
db/schema.sql
```

This creates:

- TaskManagerDB
- Departments
- Employees
- Tasks

### 2. Insert seed data

Run:

```text
db/seed.sql
```

The seed includes:

- 3 departments
- 6 employees
- 10 tasks
- Mixed statuses
- Some overdue tasks

### 3. Create stored procedures

Run:

```text
db/stored_procedures.sql
```

The stored procedures include:

- usp_GetEmployeeTaskSummary
- usp_GetAllTasks
- usp_AssignTask
- usp_UpdateTaskStatus
- usp_GetOverdueTasks
- usp_RebalanceTasks - bonus

---

## SQL Server Login Setup

The API connects to SQL Server using SQL Authentication.

Example SQL login for local development:

```sql
USE master;
GO

CREATE LOGIN taskmanager_user 
WITH PASSWORD = 'YourStrongPasswordHere!';
GO

USE TaskManagerDB;
GO

CREATE USER taskmanager_user FOR LOGIN taskmanager_user;
GO

ALTER ROLE db_owner ADD MEMBER taskmanager_user;
GO
```

Make sure SQL Server is configured to allow:

```text
SQL Server and Windows Authentication mode
```

Also make sure TCP/IP is enabled and SQL Server listens on port 1433.

---

## Backend Setup

Go to the server folder:

```bash
cd server
```

Install dependencies:

```bash
npm install
```

Create a `.env` file based on `.env.example`:

```env
PORT=5000

DB_SERVER=localhost
DB_PORT=1433
DB_DATABASE=TaskManagerDB
DB_USER=taskmanager_user
DB_PASSWORD=YourStrongPasswordHere!
DB_ENCRYPT=false
DB_TRUST_SERVER_CERTIFICATE=true
```

Start the API:

```bash
npm run dev
```

The API runs on:

```text
http://localhost:5000
```

---

## API Endpoints

### Health check

```http
GET /health
```

### Get employee task summary

```http
GET /employees
```

Calls:

```sql
usp_GetEmployeeTaskSummary
```

### Get all tasks

```http
GET /tasks
```

Calls:

```sql
usp_GetAllTasks
```

### Update task status

```http
PATCH /tasks/:id/status
```

Body example:

```json
{
  "status": "In Progress"
}
```

Calls:

```sql
usp_UpdateTaskStatus
```

Valid transitions:

```text
Pending -> In Progress
In Progress -> Done
```

Invalid transitions return a clear error message.

---

## Frontend Setup

Go to the client folder:

```bash
cd client
```

Install dependencies:

```bash
npm install
```

Start React:

```bash
npm run dev
```

The React app runs on:

```text
http://localhost:5173
```

The page displays:

- Employee name
- Department
- Total tasks
- Pending tasks
- In Progress tasks
- Done tasks

---
## UI Design Note

The frontend design was improved with the assistance of a UI/UX design skill to create a cleaner and more professional dashboard-style interface.

The implementation still follows the assignment requirements: a single React page, functional components, useState, useEffect, loading state, error handling, and a plain HTML table styled with custom CSS.

---

## Assumptions

- Tasks may initially be unassigned, so `Tasks.AssignedTo` is nullable.
- All database operations from the API are done through stored procedures.
- No authentication or pagination is implemented, according to the assignment requirements.
- `usp_RebalanceTasks` is implemented as a bonus stored procedure.
- The API and UI were intentionally kept simple and functional because the main focus of the assignment is SQL quality.

---

## Notes

The main focus of this assignment is SQL quality.

The Node.js API calls stored procedures only, without inline SQL queries.

The React frontend contains one simple summary screen, as required.