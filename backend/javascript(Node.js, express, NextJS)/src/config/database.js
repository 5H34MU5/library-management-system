const mysql = require('mysql2/promise');
const environment = require('./environment');

// Provides the shared MySQL connection pool used by every repository.
const pool = mysql.createPool({
  ...environment.database,
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
});

module.exports = pool;
