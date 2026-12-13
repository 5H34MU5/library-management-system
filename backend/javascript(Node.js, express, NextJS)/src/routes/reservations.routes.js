const express = require('express');
const reservationsController = require('../controllers/reservations.controller');
const validate = require('../middlewares/validate.middleware');
const reservationsSchema = require('../schemas/reservations.schema');

// Defines reservations API routes and connects them to controllers.
//
// This router is mounted by the group leader in app.js at /v1/reservations,
// so the paths below are relative to that prefix.
//
// TODO (auth middleware not written yet): once auth.middleware.js exports its login check,
// add it before every route, for example:
//   router.use(authenticate);
// Until then the controller refuses any request that has no request.user (401).

const router = express.Router();

router.get('/', reservationsController.listReservations);
router.post(
  '/',
  validate(reservationsSchema.createReservationBody),
  reservationsController.createReservation
);
router.get('/:reservation_id', reservationsController.getReservation);
router.delete('/:reservation_id', reservationsController.cancelReservation);

module.exports = router;