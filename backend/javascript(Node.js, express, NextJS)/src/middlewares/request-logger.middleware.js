const logger = require('../config/logger');

const SENSITIVE_QUERY_PARAMETER_PATTERN =
  /(authorization|password|passwd|secret|token|credential|api[_-]?key|jwt)/i;

function getSafeRequestUrl(originalUrl) {
  const queryStart = originalUrl.indexOf('?');

  if (queryStart === -1) {
    return originalUrl;
  }

  const path = originalUrl.slice(0, queryStart);
  const query = new URLSearchParams(originalUrl.slice(queryStart + 1));

  query.forEach((_value, key) => {
    if (SENSITIVE_QUERY_PARAMETER_PATTERN.test(key)) {
      query.set(key, '[REDACTED]');
    }
  });

  return `${path}?${query.toString()}`;
}

function logRequest(request, response) {
  const responseTime = Number(process.hrtime.bigint() - request.requestStartedAt) / 1e6;
  const requestUrl = getSafeRequestUrl(request.originalUrl);
  const message = `${request.method} ${requestUrl} ${response.statusCode} - ${responseTime.toFixed(2)}ms`;

  if (response.statusCode >= 500) {
    logger.error(message);
  } else if (response.statusCode >= 400) {
    logger.warn(message);
  } else {
    logger.info(message);
  }
}

module.exports = (request, response, next) => {
  request.requestStartedAt = process.hrtime.bigint();
  response.once('finish', () => logRequest(request, response));
  next();
};
