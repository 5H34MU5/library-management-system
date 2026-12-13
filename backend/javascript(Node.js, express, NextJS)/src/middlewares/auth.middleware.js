const jwt = require('jsonwebtoken');
const environment = require('../config/environment');
const ApiError = require('../utils/ApiError');

function authenticate(request, response, next) {
  try {
    const authorization = request.headers.authorization;

    if (!authorization || !authorization.startsWith('Bearer ')) {
      return next(new ApiError(401, 'Authentication required'));
    }

    const token = authorization.slice(7).trim();

    if (!environment.jwt.secret) {
      return next(new ApiError(500, 'JWT authentication is not configured'));
    }

    const decoded = jwt.verify(token, environment.jwt.secret);

    request.user = decoded.user || decoded;
    response.locals.authUser = request.user;

    return next();
  } catch (error) {
    return next(new ApiError(401, 'Invalid or expired authentication token'));
  }
}

module.exports = { authenticate };
