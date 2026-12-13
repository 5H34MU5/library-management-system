// Forwards rejected asynchronous route handlers to Express error middleware.
module.exports = (handler) => (request, response, next) => {
  Promise.resolve(handler(request, response, next)).catch(next);
};
