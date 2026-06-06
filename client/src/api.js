const API_BASE_URL = 'http://localhost:5000';

export async function getEmployeeTaskSummary() {
  const response = await fetch(`${API_BASE_URL}/employees`);

  if (!response.ok) {
    throw new Error('Failed to load employee task summary');
  }

  return response.json();
}