const express = require('express');
const ApiError = require('../utils/ApiError');
const membersController = require('../controllers/members.controller');
const authMiddleware = require('../middlewares/auth.middleware');
const roleMiddleware = require('../middlewares/role.middleware');
const validate = require('../middlewares/validate.middleware');
const { registerMemberBody, updateMemberBody } = require('../schemas/members.schema');

// Defines members API routes and connects them to controllers. Mounted by app.js at /v1/members.
const router = express.Router();

// The auth and role middlewares belong to the Auth module (B6) and are still empty in the scaffold.
// Until they exist, protected routes FAIL CLOSED (503) instead of crashing app.js or running unprotected.
// TODO: delete this block once auth.middleware exports authenticate
// and role.middleware exports authorize(...roles).
const notReady = (name) => (_request, _response, next) =>
  next(new ApiError(503, `${name} is not available yet`));
const authenticate = typeof authMiddleware.authenticate === 'function'
  ? authMiddleware.authenticate
  : notReady('Authentication');
const authorize = typeof roleMiddleware.authorize === 'function'
  ? roleMiddleware.authorize
  : () => notReady('Authorization');

// Librarians only.
router.get('/', authenticate, authorize('librarian'), membersController.list);

// Public registration, as in the main spec.
router.post('/', validate(registerMemberBody), membersController.register);

// The member themselves or a librarian (checked in the service).
router.get('/:member_id', authenticate, membersController.getOne);
router.patch('/:member_id', authenticate, validate(updateMemberBody), membersController.update);

// Librarians only.
router.post('/:member_id/deactivate', authenticate, authorize('librarian'), membersController.deactivate);

module.exports = router;
