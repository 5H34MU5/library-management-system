const app = require('./app');
const environment = require('./config/environment');
const logger = require('./config/logger');
const pool = require('./config/database');
const reservationsRepository = require('./repositories/reservations.repository');

const RESERVATION_EXPIRY_INTERVAL_MS = 60 * 1000;
let reservationExpiryRunning = false;

// Expire overdue holds and promote the next waiting members periodically.
// Prevent overlapping sweeps if a database operation takes longer than expected.
async function runReservationExpirySweep() {
  if (reservationExpiryRunning) return;

  reservationExpiryRunning = true;
  try {
    const processedBooks = await reservationsRepository.expireOverdueHolds();
    if (processedBooks > 0) {
      logger.info(`Reservation expiry sweep processed ${processedBooks} book(s)`);
    }
  } catch (error) {
    logger.error('Reservation expiry sweep failed', error);
  } finally {
    reservationExpiryRunning = false;
  }
}

const reservationExpiryTimer = setInterval(
  runReservationExpirySweep,
  RESERVATION_EXPIRY_INTERVAL_MS
);
reservationExpiryTimer.unref();

// Starts the HTTP server and owns application lifecycle cleanup.
const server = app.listen(environment.port, () => {
  logger.info(`Server listening on port ${environment.port}`);
});

async function shutdown(signal) {
  logger.info(`${signal} received; shutting down`);
  clearInterval(reservationExpiryTimer);

  server.close(async (error) => {
    if (error) {
      logger.error('HTTP server shutdown failed', error);
      process.exitCode = 1;
    }

    await pool.end();
    process.exit();
  });
}

process.once('SIGINT', () => shutdown('SIGINT'));
process.once('SIGTERM', () => shutdown('SIGTERM'));
