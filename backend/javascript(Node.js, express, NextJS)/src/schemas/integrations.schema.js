// Defines Joi validation schemas for integration requests.
const Joi = require('joi');

const verifyStudentQuery = Joi.object({
  regNo: Joi.string().trim().pattern(/^[A-Za-z0-9/-]{3,30}$/).required()
});

const isbnParams = Joi.object({
  isbn: Joi.string()
    .pattern(/^(?:\d[- ]?){9}[\dXx]$|^(?:\d[- ]?){12}\d$/)
    .required()
});

const initiatePaymentBody = Joi.object({
  fineId: Joi.number().integer().min(1).required(),
  phone: Joi.string().pattern(/^(\+?254|0)?[71]\d{8}$/)
});

const callbackParams = Joi.object({
  callbackToken: Joi.string().min(32).max(128).required()
});

const callbackBody = Joi.object({
  Body: Joi.object({
    stkCallback: Joi.object({
      MerchantRequestID: Joi.string().required(),
      CheckoutRequestID: Joi.string().required(),
      ResultCode: Joi.number().integer().required(),
      ResultDesc: Joi.string().allow('').required(),
      CallbackMetadata: Joi.object({
        Item: Joi.array().items(
          Joi.object({
            Name: Joi.string().required(),
            Value: Joi.alternatives(Joi.string(), Joi.number())
          }).unknown(true)
        )
      }).unknown(true)
    }).unknown(true).required()
  }).unknown(true).required()
}).unknown(true);

const statusParams = Joi.object({
  checkoutRequestId: Joi.string().max(64).required()
});

const statusQuery = Joi.object({
  refresh: Joi.boolean().default(false)
});

module.exports = {
  verifyStudentQuery,
  isbnParams,
  initiatePaymentBody,
  callbackParams,
  callbackBody,
  statusParams,
  statusQuery
};