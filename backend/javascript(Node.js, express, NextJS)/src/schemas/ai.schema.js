
const Joi = require('joi');

// 1. Book recommendations
const recommendationsParams = Joi.object({
  member_id: Joi.number().integer().positive().required(),
}).unknown(false);

const recommendationsQuery = Joi.object({
  limit: Joi.number().integer().min(1).max(20).default(10),
}).unknown(false);

// 2. Intelligent book search
const searchQuery = Joi.object({
  query: Joi.string().trim().min(2).max(500).required(),
  category_id: Joi.number().integer().positive(),
  page: Joi.number().integer().min(1).default(1),
  limit: Joi.number().integer().min(1).max(50).default(10),
}).unknown(false);

// 3. Demand forecasting
const forecastQuery = Joi.object({
  category_id: Joi.number().integer().positive(),
  forecast_days: Joi.number().integer().min(7).max(90).default(30),
}).unknown(false);

// 4. Book categorization
const categorizeRequest = Joi.object({
  title: Joi.string().trim().min(1).max(255).required(),
  description: Joi.string().trim().min(10).max(5000).required(),
  isbn: Joi.string().trim().max(20),
  author: Joi.string().trim().max(255),
}).unknown(false);

// 5. Library chatbot
const chatRequest = Joi.object({
  conversation_id: Joi.string().uuid({ version: 'uuidv4' }).allow(null),
  message: Joi.string().trim().min(1).max(2000).required(),
}).unknown(false);

module.exports = {
  recommendationsParams,
  recommendationsQuery,
  searchQuery,
  forecastQuery,
  categorizeRequest,
  chatRequest,
};
