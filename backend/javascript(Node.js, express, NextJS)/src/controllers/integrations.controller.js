// Handles HTTP requests for external integrations and delegates work to its service.
const integrationsService = require('./integrations.services');

function sendError(res, err) {
  const status = err.statusCode || 500;
  res.status(status).json({
    code: err.code || 'INTERNAL_ERROR',
    message: status === 500 ? 'Unexpected server error' : err.message
  });
}

exports.verifyStudentEnrollment = async (req, res) => {
  try {
    const result = await integrationsService.verifyStudentEnrollment(req.validated.query.regNo);
    res.status(200).json(result);
  } catch (err) {
    sendError(res, err);
  }
};

exports.lookupBookByIsbn = async (req, res) => {
  try {
    const result = await integrationsService.lookupBookByIsbn(req.validated.params.isbn);
    res.status(200).json(result);
  } catch (err) {
    sendError(res, err);
  }
};

exports.initiateMpesaPayment = async (req, res) => {
  try {
    const result = await integrationsService.initiateMpesaPayment(
      req.validated.body,
      req.user,
      req.get('Idempotency-Key')
    );
    res.status(202).json(result);
  } catch (err) {
    sendError(res, err);
  }
};

exports.receiveMpesaCallback = async (req, res) => {
  try {
    await integrationsService.handleMpesaCallback(req.validated.params.callbackToken, req.validated.body);
    res.status(200).json({ ResultCode: 0, ResultDesc: 'Accepted' });
  } catch (err) {
    sendError(res, err);
  }
};

exports.getMpesaPaymentStatus = async (req, res) => {
  try {
    const result = await integrationsService.getMpesaPaymentStatus(
      req.validated.params.checkoutRequestId,
      req.validated.query.refresh,
      req.user
    );
    res.status(200).json(result);
  } catch (err) {
    sendError(res, err);
  }
};