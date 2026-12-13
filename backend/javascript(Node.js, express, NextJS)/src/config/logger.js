// Provides a small shared logger interface for application events and errors.
const logger = {
  info(message, details) {
    console.info(`[INFO] ${message}`, details || '');
  },
  warn(message, details) {
    console.warn(`[WARN] ${message}`, details || '');
  },
  error(message, error) {
    console.error(`[ERROR] ${message}`, error || '');
  },
};

module.exports = logger;
