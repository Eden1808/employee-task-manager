const express = require('express');
const router = express.Router();

const { sql, getPool } = require('../db');

router.get('/', async (req, res) => {
  try {
    const pool = await getPool();

    const result = await pool
      .request()
      .execute('dbo.usp_GetAllTasks');

    res.json(result.recordset);
  } catch (error) {
    res.status(500).json({
      message: 'Failed to get tasks',
      error: error.message
    });
  }
});

router.patch('/:id/status', async (req, res) => {
  try {
    const taskId = Number(req.params.id);
    const { status } = req.body;

    if (!Number.isInteger(taskId) || taskId <= 0) {
      return res.status(400).json({
        message: 'Invalid task id'
      });
    }

    if (!status) {
      return res.status(400).json({
        message: 'Status is required'
      });
    }

    const pool = await getPool();

    await pool
      .request()
      .input('TaskID', sql.Int, taskId)
      .input('NewStatus', sql.NVarChar(20), status)
      .execute('dbo.usp_UpdateTaskStatus');

    res.json({
      message: 'Task status updated successfully'
    });
  } catch (error) {
    res.status(400).json({
      message: 'Failed to update task status',
      error: error.message
    });
  }
});

module.exports = router;