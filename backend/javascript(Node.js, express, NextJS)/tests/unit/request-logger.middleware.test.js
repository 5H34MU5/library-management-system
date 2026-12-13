const { EventEmitter } = require('node:events');

jest.mock('../../src/config/logger', () => ({
  info: jest.fn(),
  warn: jest.fn(),
  error: jest.fn(),
}));

const logger = require('../../src/config/logger');
const requestLoggerMiddleware = require('../../src/middlewares/request-logger.middleware');

function createResponse(statusCode) {
  const response = new EventEmitter();
  response.statusCode = statusCode;
  return response;
}

describe('requestLoggerMiddleware', () => {
  beforeEach(() => {
    jest.clearAllMocks();
  });

  it('logs successful requests with their method, URL, status, and response time', () => {
    const request = {
      method: 'GET',
      originalUrl: '/books?search=library',
    };
    const response = createResponse(200);
    const next = jest.fn();

    requestLoggerMiddleware(request, response, next);
    response.emit('finish');

    expect(next).toHaveBeenCalledTimes(1);
    expect(logger.info).toHaveBeenCalledWith(
      expect.stringMatching(/^GET \/books\?search=library 200 - \d+\.\d{2}ms$/),
    );
  });

  it('redacts sensitive query parameters', () => {
    const request = {
      method: 'POST',
      originalUrl:
        '/auth/login?password=secret&Authorization=Bearer%20token&refresh_token=secret',
    };
    const response = createResponse(401);

    requestLoggerMiddleware(request, response, jest.fn());
    response.emit('finish');

    expect(logger.warn).toHaveBeenCalledWith(
      expect.stringMatching(
        /^POST \/auth\/login\?password=%5BREDACTED%5D&Authorization=%5BREDACTED%5D&refresh_token=%5BREDACTED%5D 401 - \d+\.\d{2}ms$/,
      ),
    );
    expect(logger.warn.mock.calls[0][0]).not.toContain('secret');
    expect(logger.warn.mock.calls[0][0]).not.toContain('Bearer');
  });

  it('logs server errors without adding error details', () => {
    const request = {
      method: 'GET',
      originalUrl: '/books',
    };
    const response = createResponse(500);

    requestLoggerMiddleware(request, response, jest.fn());
    response.emit('finish');

    expect(logger.error).toHaveBeenCalledWith(
      expect.stringMatching(/^GET \/books 500 - \d+\.\d{2}ms$/),
    );
    expect(logger.error.mock.calls[0]).toHaveLength(1);
  });
});
