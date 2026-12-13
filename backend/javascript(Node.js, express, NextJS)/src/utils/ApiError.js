// Represents expected application errors with an HTTP status code.
class ApiError extends Error {
  constructor(statusCode, message, errors) {
    super(message);
    this.statusCode = statusCode;

    if (Array.isArray(errors) && errors.length > 0) {
      this.errors = errors;
    }
  }
}

module.exports = ApiError;
