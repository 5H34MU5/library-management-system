const ApiError = require('../utils/ApiError');
const ApiResponse = require('../utils/ApiResponse');
const asyncHandler = require('../utils/asyncHandler');
const reservationsService = require('../services/reservations.service');
const reservationsSchema = require('../schemas/reservations.schema');

// Handles HTTP requests for the reservations module and delegates work to its service.
//
// The POST body is validated by the shared validate.middleware.js (see the routes file).
// That middleware only checks the body, so URL params and query values are checked here,
// and failures use the same format: 422, "Validation failed" and a { field, message } list.
//
// ASSUMPTION: the auth middleware puts the verified token's user on request.user
// as { id, role }. Confirm the name with the auth team.

function validateInput(schema, input, fallbackField) {
  const { value, error } = schema.validate(input, { abortEarly: false });
  if (error) {
    const errors = error.details.map((detail) => ({
      field: detail.path.join('.') || fallbackField,
      message: detail.message.replace(/^"[^"]+" /, ''),
    }));
    throw new ApiError(422, 'Validation failed', errors);
  }
  return value;
}

function getCurrentUser(request) {
  if (!request.user) {
    throw new ApiError(401, 'Authentication required');
  }
  return request.user;
}

// GET /reservations
const listReservations = asyncHandler(async (request, response) => {
  const currentUser = getCurrentUser(request);
  const query = validateInput(reservationsSchema.listReservationsQuery, request.query, 'query');

  const { data, meta } = await reservationsService.listReservations(currentUser, query);

  response
    .status(200)
    .json(ApiResponse.paginated(data, meta, 'Reservations retrieved successfully'));
});

// GET /reservations/{reservation_id}
const getReservation = asyncHandler(async (request, response) => {
  const currentUser = getCurrentUser(request);
  const { reservation_id: reservationId } = validateInput(
    reservationsSchema.reservationIdParams,
    request.params,
    'reservation_id'
  );

  const reservation = await reservationsService.getReservation(currentUser, reservationId);

  response
    .status(200)
    .json(ApiResponse.success(reservation, 'Reservation retrieved successfully'));
});

// POST /reservations
const createReservation = asyncHandler(async (request, response) => {
  const currentUser = getCurrentUser(request);

  // request.body was already validated and cleaned by validate.middleware.js
  const reservation = await reservationsService.createReservation(currentUser, request.body);

  response
    .status(201)
    .json(ApiResponse.success(reservation, 'Reservation created successfully'));
});

// DELETE /reservations/{reservation_id}
const cancelReservation = asyncHandler(async (request, response) => {
  const currentUser = getCurrentUser(request);
  const { reservation_id: reservationId } = validateInput(
    reservationsSchema.reservationIdParams,
    request.params,
    'reservation_id'
  );

  await reservationsService.cancelReservation(currentUser, reservationId);

  response.status(204).send();
});

module.exports = {
  listReservations,
  getReservation,
  createReservation,
  cancelReservation,
};