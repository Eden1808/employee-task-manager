const express = require('express');
const cors = require('cors');
require('dotenv').config();

const employeesRoutes = require('./routes/employees.routes');
const tasksRoutes = require('./routes/tasks.routes');

const app = express();

app.use(cors());
app.use(express.json());

app.use('/employees', employeesRoutes);
app.use('/tasks', tasksRoutes);

app.get('/health', (req, res) => {
  res.json({ message: 'API is running' });
});

const port = process.env.PORT || 5000;

app.listen(port, () => {
  console.log(`Server is running on port ${port}`);
});