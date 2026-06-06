import { useEffect, useState } from 'react';
import { getEmployeeTaskSummary } from './api';
import './App.css';

function App() {
  const [employees, setEmployees] = useState([]);
  const [isLoading, setIsLoading] = useState(true);
  const [errorMessage, setErrorMessage] = useState('');

  useEffect(() => {
    async function loadEmployees() {
      try {
        const data = await getEmployeeTaskSummary();
        setEmployees(data);
      } catch (error) {
        setErrorMessage('Could not load employee task summary. Please try again later.');
      } finally {
        setIsLoading(false);
      }
    }

    loadEmployees();
  }, []);

  const totalEmployees = employees.length;
  const totalTasks = employees.reduce((sum, employee) => sum + employee.TotalTasks, 0);
  const totalPending = employees.reduce((sum, employee) => sum + employee.PendingTasks, 0);
  const totalInProgress = employees.reduce((sum, employee) => sum + employee.InProgressTasks, 0);
  const totalDone = employees.reduce((sum, employee) => sum + employee.DoneTasks, 0);

  return (
    <main className="page">
      <section className="dashboard">
        <div className="hero">
          <div>
            <p className="eyebrow">Internal Task Manager</p>
            <h1>Employee Task Summary</h1>
            <p className="subtitle">
              A clean overview of assigned tasks by employee, department, and status.
            </p>
          </div>

          <div className="heroBadge">
            <span>SQL Powered</span>
            <strong>Stored Procedures</strong>
          </div>
        </div>

        {!isLoading && !errorMessage && (
          <div className="statsGrid">
            <article className="statCard">
              <span className="statLabel">Employees</span>
              <strong>{totalEmployees}</strong>
            </article>

            <article className="statCard">
              <span className="statLabel">Total Tasks</span>
              <strong>{totalTasks}</strong>
            </article>

            <article className="statCard pending">
              <span className="statLabel">Pending</span>
              <strong>{totalPending}</strong>
            </article>

            <article className="statCard progress">
              <span className="statLabel">In Progress</span>
              <strong>{totalInProgress}</strong>
            </article>

            <article className="statCard done">
              <span className="statLabel">Done</span>
              <strong>{totalDone}</strong>
            </article>
          </div>
        )}

        <section className="tableCard">
          <div className="tableHeader">
            <div>
              <h2>Team workload</h2>
              <p>Task distribution grouped by employee.</p>
            </div>
          </div>

          {isLoading && (
            <div className="stateBox">
              <div className="spinner" />
              <p>Loading employees...</p>
            </div>
          )}

          {!isLoading && errorMessage && (
            <div className="errorBox">
              <strong>Something went wrong</strong>
              <p>{errorMessage}</p>
            </div>
          )}

          {!isLoading && !errorMessage && (
            <div className="tableWrapper">
              <table>
                <thead>
                  <tr>
                    <th>Employee Name</th>
                    <th>Department</th>
                    <th>Total Tasks</th>
                    <th>Pending</th>
                    <th>In Progress</th>
                    <th>Done</th>
                  </tr>
                </thead>

                <tbody>
                  {employees.map((employee) => (
                    <tr key={employee.EmployeeID}>
                      <td>
                        <div className="employeeCell">
                          <div className="avatar">
                            {employee.FullName.charAt(0)}
                          </div>
                          <span>{employee.FullName}</span>
                        </div>
                      </td>
                      <td>{employee.DepartmentName}</td>
                      <td>
                        <span className="totalBadge">{employee.TotalTasks}</span>
                      </td>
                      <td>
                        <span className="statusBadge pendingBadge">
                          {employee.PendingTasks}
                        </span>
                      </td>
                      <td>
                        <span className="statusBadge progressBadge">
                          {employee.InProgressTasks}
                        </span>
                      </td>
                      <td>
                        <span className="statusBadge doneBadge">
                          {employee.DoneTasks}
                        </span>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </section>
      </section>
    </main>
  );
}

export default App;