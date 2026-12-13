const ApiError = require('../utils/ApiError');

// Creates a consistent error for requests that do not match a route.
module.exports = (request, _response, next) => {
  next(new ApiError(404, `Route not found: ${request.method} ${request.originalUrl}`));
};
