const ApiError = require('../utils/ApiError');
const ApiResponse = require('../utils/ApiResponse');

function isValidStatusCode(statusCode) {
  return Number.isInteger(statusCode) && statusCode >= 400 && statusCode <= 599;
}

// Converts application errors into consistent API error responses.
module.exports = (error, _request, response, _next) => {
  const isKnownError = error instanceof ApiError;
  const statusCode = isKnownError && isValidStatusCode(error.statusCode)
    ? error.statusCode
    : 500;
  const message = statusCode === 500 ? 'Internal server error' : error.message;
  const errors = isKnownError ? error.errors : undefined;

  response.status(statusCode).json(ApiResponse.error(message, errors));
};
