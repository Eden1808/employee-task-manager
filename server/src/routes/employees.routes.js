const express = require('express');
const router = express.Router();

const { getPool } = require('../db');

router.get('/', async (req, res) => {
  try {
    const pool = await getPool();

    const result = await pool
      .request()
      .execute('dbo.usp_GetEmployeeTaskSummary');

    res.json(result.recordset);
  } catch (error) {
    res.status(500).json({
      message: 'Failed to get employee task summary',
      error: error.message
    });
  }
});

module.exports = router;