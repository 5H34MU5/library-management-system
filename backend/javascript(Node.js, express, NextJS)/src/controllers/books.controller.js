const asyncHandler = require('../utils/asyncHandler');
const service = require('../services/books.service');

// Builds the Section 7 response shape directly, because the shared ApiResponse
// class currently returns a different format. Switch to it if Kevin updates it.
const ok = (res, status, message, data, meta) =>
  res.status(status).json({ success: true, message, data, ...(meta && { meta }) });

module.exports = {
  listBooks: asyncHandler(async (req, res) => {
    const { rows, meta } = await service.list(res.locals.query);
    ok(res, 200, 'Books retrieved successfully', rows, meta);
  }),
  createBook: asyncHandler(async (req, res) =>
    ok(res, 201, 'Book created successfully', await service.create(req.body))),
  getBook: asyncHandler(async (req, res) =>
    ok(res, 200, 'Book retrieved successfully', await service.get(Number(req.params.bookId)))),
  replaceBook: asyncHandler(async (req, res) =>
    ok(res, 200, 'Book updated successfully', await service.replace(Number(req.params.bookId), req.body))),
  updateBook: asyncHandler(async (req, res) =>
    ok(res, 200, 'Book updated successfully', await service.update(Number(req.params.bookId), req.body))),
  deleteBook: asyncHandler(async (req, res) => {
    await service.remove(Number(req.params.bookId));
    res.status(204).send();
  }),
};
