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

  return (
    <main className="page">
      <section className="card">
        <div className="header">
          <div>
            <h1>Employee Task Summary</h1>
            <p>Overview of assigned tasks by employee and status.</p>
          </div>
        </div>

        {isLoading && <p className="message">Loading employees...</p>}

        {!isLoading && errorMessage && (
          <p className="error">{errorMessage}</p>
        )}

        {!isLoading && !errorMessage && (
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
                  <td>{employee.FullName}</td>
                  <td>{employee.DepartmentName}</td>
                  <td>{employee.TotalTasks}</td>
                  <td>{employee.PendingTasks}</td>
                  <td>{employee.InProgressTasks}</td>
                  <td>{employee.DoneTasks}</td>
                </tr>
              ))}
            </tbody>
          </table>
        )}
      </section>
    </main>
  );
}

export default App;