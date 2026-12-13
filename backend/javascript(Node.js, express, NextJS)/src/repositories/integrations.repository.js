// Persists and retrieves integration data through the shared database pool.
const pool = require('../../config/db');

function executorFor(connection) {
  return connection || pool;
}

async function withTransaction(work) {
  const connection = await pool.getConnection();
  try {
    await connection.beginTransaction();
    const result = await work(connection);
    await connection.commit();
    return result;
  } catch (err) {
    await connection.rollback();
    throw err;
  } finally {
    connection.release();
  }
}

function mapPayment(row) {
  if (!row) return null;
  return {
    id: row.id,
    fineId: row.fine_id,
    memberId: row.member_id,
    phone: row.phone,
    amount: Number(row.amount),
    checkoutRequestId: row.checkout_request_id,
    merchantRequestId: row.merchant_request_id,
    status: row.status,
    mpesaReceipt: row.mpesa_receipt,
    resultCode: row.result_code,
    resultDesc: row.result_desc,
    initiatedAt: row.initiated_at,
    completedAt: row.completed_at
  };
}

/* ---------- Members and books (registry and catalogue lookups) ---------- */

async function findMemberByRegNo(regNo) {
  const [rows] = await pool.query(
    'SELECT id, reg_no, full_name, member_type, is_active FROM members WHERE reg_no = ? LIMIT 1',
    [regNo]
  );
  if (!rows[0]) return null;
  return {
    id: rows[0].id,
    regNo: rows[0].reg_no,
    fullName: rows[0].full_name,
    memberType: rows[0].member_type,
    isActive: Boolean(rows[0].is_active)
  };
}

async function findMemberById(memberId) {
  const [rows] = await pool.query(
    'SELECT id, phone, is_active FROM members WHERE id = ? LIMIT 1',
    [memberId]
  );
  if (!rows[0]) return null;
  return { id: rows[0].id, phone: rows[0].phone, isActive: Boolean(rows[0].is_active) };
}

async function countUnpaidFinesForMember(memberId) {
  const [rows] = await pool.query(
    "SELECT COUNT(*) AS unpaid_count FROM fines INNER JOIN loans ON loans.id = fines.loan_id WHERE loans.member_id = ? AND fines.status = 'unpaid'",
    [memberId]
  );
  return Number(rows[0].unpaid_count);
}

async function findBookByIsbn(isbn) {
  const [rows] = await pool.query(
    'SELECT id, isbn, title, description, publisher, published_year FROM books WHERE isbn = ? LIMIT 1',
    [isbn]
  );
  if (!rows[0]) return null;
  return {
    id: rows[0].id,
    isbn: rows[0].isbn,
    title: rows[0].title,
    description: rows[0].description,
    publisher: rows[0].publisher,
    publishedYear: rows[0].published_year
  };
}

async function findAuthorNamesByBookId(bookId) {
  const [rows] = await pool.query(
    'SELECT authors.name FROM book_authors INNER JOIN authors ON authors.id = book_authors.author_id WHERE book_authors.book_id = ? ORDER BY authors.name',
    [bookId]
  );
  return rows.map((row) => row.name);
}

/* ---------- Fines and payments ---------- */

async function findFineById(fineId, connection, lock = false) {
  const sql =
    'SELECT fines.id, fines.loan_id, fines.amount, fines.status, loans.member_id ' +
    'FROM fines INNER JOIN loans ON loans.id = fines.loan_id ' +
    `WHERE fines.id = ?${lock ? ' FOR UPDATE' : ''}`;
  const [rows] = await executorFor(connection).query(sql, [fineId]);
  if (!rows[0]) return null;
  return {
    id: rows[0].id,
    loanId: rows[0].loan_id,
    memberId: rows[0].member_id,
    amount: Number(rows[0].amount),
    status: rows[0].status
  };
}

async function findPendingPaymentForFine(fineId, connection) {
  const [rows] = await executorFor(connection).query(
    "SELECT * FROM mpesa_payments WHERE fine_id = ? AND status = 'pending' LIMIT 1",
    [fineId]
  );
  return mapPayment(rows[0]);
}

async function findPaymentByIdempotencyKey(idempotencyKey, connection) {
  const [rows] = await executorFor(connection).query(
    'SELECT * FROM mpesa_payments WHERE idempotency_key = ?',
    [idempotencyKey]
  );
  return mapPayment(rows[0]);
}

async function findPaymentByCheckoutRequestId(checkoutRequestId, connection, lock = false) {
  const [rows] = await executorFor(connection).query(
    `SELECT * FROM mpesa_payments WHERE checkout_request_id = ?${lock ? ' FOR UPDATE' : ''}`,
    [checkoutRequestId]
  );
  return mapPayment(rows[0]);
}

async function createPayment({ fineId, memberId, phone, amount, idempotencyKey }, connection) {
  const [result] = await executorFor(connection).query(
    "INSERT INTO mpesa_payments (fine_id, member_id, phone, amount, status, idempotency_key, initiated_at) VALUES (?, ?, ?, ?, 'pending', ?, UTC_TIMESTAMP(3))",
    [fineId, memberId, phone, amount, idempotencyKey || null]
  );
  return result.insertId;
}

async function attachCheckoutIds(paymentId, checkoutRequestId, merchantRequestId) {
  await pool.query(
    'UPDATE mpesa_payments SET checkout_request_id = ?, merchant_request_id = ? WHERE id = ?',
    [checkoutRequestId, merchantRequestId, paymentId]
  );
}

async function markPaymentFailed(paymentId, resultDesc) {
  await pool.query(
    "UPDATE mpesa_payments SET status = 'failed', result_desc = ?, completed_at = UTC_TIMESTAMP(3) WHERE id = ? AND status = 'pending'",
    [String(resultDesc || '').slice(0, 255), paymentId]
  );
}

async function updatePaymentResult(paymentId, { status, resultCode, resultDesc, receipt }, connection) {
  await executorFor(connection).query(
    'UPDATE mpesa_payments SET status = ?, result_code = ?, result_desc = ?, mpesa_receipt = ?, completed_at = UTC_TIMESTAMP(3) WHERE id = ?',
    [status, resultCode, String(resultDesc || '').slice(0, 255), receipt || null, paymentId]
  );
}

async function setPaymentReceipt(paymentId, fineId, receipt, connection) {
  const executor = executorFor(connection);
  await executor.query('UPDATE mpesa_payments SET mpesa_receipt = ? WHERE id = ?', [receipt, paymentId]);
  await executor.query(
    "UPDATE fines SET mpesa_receipt = ? WHERE id = ? AND status = 'paid' AND mpesa_receipt IS NULL",
    [receipt, fineId]
  );
}

async function markFinePaid(fineId, receipt, connection) {
  await executorFor(connection).query(
    "UPDATE fines SET status = 'paid', paid_at = UTC_TIMESTAMP(3), mpesa_receipt = ? WHERE id = ? AND status = 'unpaid'",
    [receipt || null, fineId]
  );
}

module.exports = {
  withTransaction,
  findMemberByRegNo,
  findMemberById,
  countUnpaidFinesForMember,
  findBookByIsbn,
  findAuthorNamesByBookId,
  findFineById,
  findPendingPaymentForFine,
  findPaymentByIdempotencyKey,
  findPaymentByCheckoutRequestId,
  createPayment,
  attachCheckoutIds,
  markPaymentFailed,
  updatePaymentResult,
  setPaymentReceipt,
  markFinePaid
};