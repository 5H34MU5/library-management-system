const pool = require('../config/database');
const ApiError = require('../utils/ApiError');

const loanSelect = `
  SELECT
    l.id,
    l.book_id,
    l.member_id,
    l.borrowed_at,
    l.due_date,
    l.returned_at,
    l.renewal_count,
    b.title AS book_title,
    m.full_name AS member_name,
    m.reg_no,
    CASE
      WHEN l.returned_at IS NOT NULL THEN 'returned'
      WHEN l.due_date < CURDATE() THEN 'overdue'
      ELSE 'active'
    END AS status
  FROM loans l
  JOIN books b ON b.id = l.book_id
  JOIN members m ON m.id = l.member_id
`;

const withTransaction = async (callback) => {
  const connection = await pool.getConnection();

  try {
    await connection.beginTransaction();
    const result = await callback(connection);
    await connection.commit();
    return result;
  } catch (error) {
    await connection.rollback();
    throw error;
  } finally {
    connection.release();
  }
};

module.exports = {
  async list({ member_id, status, limit, offset }) {
    const conditions = [];
    const values = [];

    if (member_id) {
      conditions.push('l.member_id = ?');
      values.push(member_id);
    }

    if (status === 'returned') {
      conditions.push('l.returned_at IS NOT NULL');
    } else if (status === 'overdue') {
      conditions.push('l.returned_at IS NULL AND l.due_date < CURDATE()');
    } else if (status === 'active') {
      conditions.push('l.returned_at IS NULL AND l.due_date >= CURDATE()');
    }

    const where = conditions.length
      ? `WHERE ${conditions.join(' AND ')}`
      : '';

    const [countRows] = await pool.query(
      `SELECT COUNT(*) AS total FROM loans l ${where}`,
      values
    );

    const [rows] = await pool.query(
      `${loanSelect} ${where}
       ORDER BY l.borrowed_at DESC
       LIMIT ? OFFSET ?`,
      [...values, Number(limit), Number(offset)]
    );

    return {
      rows,
      total: Number(countRows[0].total),
    };
  },

  async findById(id) {
    const [rows] = await pool.query(
      `${loanSelect} WHERE l.id = ? LIMIT 1`,
      [id]
    );
    return rows[0] || null;
  },

  async create({ bookId, memberId, dueDate }) {
    return withTransaction(async (connection) => {
      const [books] = await connection.query(
        'SELECT id, total_copies, title FROM books WHERE id = ? FOR UPDATE',
        [bookId]
      );

      if (!books.length) {
        throw new ApiError(404, 'Book not found');
      }

      const [members] = await connection.query(
        'SELECT id, is_active FROM members WHERE id = ? FOR UPDATE',
        [memberId]
      );

      if (!members.length) {
        throw new ApiError(404, 'Member not found');
      }

      if (!members[0].is_active) {
        throw new ApiError(403, 'This member account is inactive');
      }

      const [fines] = await connection.query(
        `SELECT COUNT(*) AS total
         FROM fines f
         JOIN loans l ON l.id = f.loan_id
         WHERE l.member_id = ? AND f.status = 'unpaid'`,
        [memberId]
      );

      if (Number(fines[0].total) > 0) {
        throw new ApiError(403, 'Member has unpaid fines and cannot borrow');
      }

      const [activeLoans] = await connection.query(
        `SELECT COUNT(*) AS total
         FROM loans
         WHERE book_id = ? AND returned_at IS NULL`,
        [bookId]
      );

      if (Number(activeLoans[0].total) >= Number(books[0].total_copies)) {
        throw new ApiError(409, 'No available copies of this book');
      }

      const [reservations] = await connection.query(
        `SELECT member_id
         FROM reservations
         WHERE book_id = ?
           AND status = 'waiting'
           AND expires_at > NOW()
         ORDER BY reserved_at ASC
         LIMIT 1
         FOR UPDATE`,
        [bookId]
      );

      if (reservations.length &&
          Number(reservations[0].member_id) !== Number(memberId)) {
        throw new ApiError(409, 'This book is reserved by another member');
      }

      const [insert] = await connection.query(
        `INSERT INTO loans (book_id, member_id, due_date)
         VALUES (?, ?, ?)`,
        [bookId, memberId, dueDate]
      );

      const [created] = await connection.query(
        `${loanSelect} WHERE l.id = ?`,
        [insert.insertId]
      );

      return created[0];
    });
  },

  async returnLoan(id) {
    return withTransaction(async (connection) => {
      const [loans] = await connection.query(
        'SELECT id, returned_at FROM loans WHERE id = ? FOR UPDATE',
        [id]
      );

      if (!loans.length) {
        throw new ApiError(404, 'Loan not found');
      }

      if (loans[0].returned_at) {
        throw new ApiError(409, 'This loan has already been returned');
      }

      await connection.query(
        'UPDATE loans SET returned_at = NOW(3) WHERE id = ?',
        [id]
      );

      const [updated] = await connection.query(
        `${loanSelect} WHERE l.id = ?`,
        [id]
      );

      return updated[0];
    });
  },

  async renew({ loanId, maxRenewals, loanPeriodDays }) {
    return withTransaction(async (connection) => {
      const [loans] = await connection.query(
        `SELECT id, book_id, member_id, due_date, returned_at, renewal_count
         FROM loans WHERE id = ? FOR UPDATE`,
        [loanId]
      );

      if (!loans.length) {
        throw new ApiError(404, 'Loan not found');
      }

      const loan = loans[0];

      if (loan.returned_at) {
        throw new ApiError(409, 'A returned loan cannot be renewed');
      }

      if (Number(loan.renewal_count) >= maxRenewals) {
        throw new ApiError(409, 'Maximum loan renewal count reached');
      }

      const [reservations] = await connection.query(
        `SELECT id
         FROM reservations
         WHERE book_id = ?
           AND member_id <> ?
           AND status = 'waiting'
           AND expires_at > NOW()
         LIMIT 1`,
        [loan.book_id, loan.member_id]
      );

      if (reservations.length) {
        throw new ApiError(409, 'This book is reserved by another member');
      }

      await connection.query(
        `UPDATE loans
         SET due_date = DATE_ADD(
           GREATEST(due_date, CURDATE()),
           INTERVAL ? DAY
         ),
         renewal_count = renewal_count + 1
         WHERE id = ?`,
        [loanPeriodDays, loanId]
      );

      const [updated] = await connection.query(
        `${loanSelect} WHERE l.id = ?`,
        [loanId]
      );

      return updated[0];
    });
  },
};
