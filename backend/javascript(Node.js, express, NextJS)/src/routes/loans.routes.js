const express = require('express');
const jwt = require('jsonwebtoken');
const controller = require('../controllers/loans.controller');
const schemas = require('../schemas/loans.schema');
const ApiError = require('../utils/ApiError');

const router = express.Router();

const authenticateLoanUser = (req, res, next) => {
  try {
    const header = req.headers.authorization || '';
    const token = header.startsWith('Bearer ') ? header.slice(7) : null;

    if (!token) throw new ApiError(401, 'Authentication token is required');

    const secret =
      process.env.JWT_SECRET ||
      process.env.ACCESS_TOKEN_SECRET ||
      process.env.JWT_ACCESS_SECRET;

    if (!secret) throw new ApiError(500, 'JWT secret is not configured');

    const decoded = jwt.verify(token, secret);
    req.user = decoded.user || decoded;

    const role = String(
      req.user.role || req.user.user_role || req.user.role_name || ''
    ).toLowerCase();

    const staffRoles = ['admin', 'librarian', 'staff', 'platform_admin'];

    res.locals.authUser = req.user;
    res.locals.isStaff = staffRoles.includes(role);

    const memberId = req.user.member_id || req.user.memberId;
    res.locals.memberId = memberId ? Number(memberId) : null;

    next();
  } catch (error) {
    next(error instanceof ApiError
      ? error
      : new ApiError(401, 'Invalid or expired authentication token'));
  }
};

const validate = (schema, source) => (req, res, next) => {
  const result = schema.validate(req[source], {
    abortEarly: false,
    stripUnknown: true,
    convert: true,
  });

  if (result.error) {
    return next(new ApiError(
      422,
      'Validation failed',
      result.error.details.map((item) => ({
        field: item.path.join('.'),
        message: item.message,
      }))
    ));
  }

  res.locals[source] = result.value;
  next();
};

const requireMemberOrStaff = (req, res, next) => {
  if (!res.locals.isStaff && !res.locals.memberId) {
    return next(new ApiError(
      403,
      'Your token must identify a library member'
    ));
  }
  next();
};

router.use(authenticateLoanUser);

router.get(
  '/',
  requireMemberOrStaff,
  validate(schemas.listQuery, 'query'),
  controller.listLoans
);

router.post(
  '/',
  validate(schemas.createLoan, 'body'),
  controller.createLoan
);

router.get(
  '/:loanId',
  validate(schemas.loanIdParam, 'params'),
  controller.getLoan
);

router.post(
  '/:loanId/return',
  validate(schemas.loanIdParam, 'params'),
  controller.returnLoan
);

router.post(
  '/:loanId/renew',
  validate(schemas.loanIdParam, 'params'),
  controller.renewLoan
);

module.exports = router;
