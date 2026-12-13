const bcrypt = require('bcrypt');
const ApiError = require('../utils/ApiError');
const membersRepository = require('../repositories/members.repository');

// Business rules for the members module.
// `actor` is the verified token holder: { id, member_id, role } or undefined for an anonymous caller.
// Identity always comes from the token, never from the request body.

const PASSWORD_SALT_ROUNDS = 10;
const isLibrarian = (actor) => actor?.role === 'librarian';

// A member may only touch their own record; a librarian may touch any record.
// Checked before the database lookup so a member cannot probe which ids exist.
function assertCanAccess(actor, memberId) {
  if (!actor) throw new ApiError(401, 'Authentication required');
  if (isLibrarian(actor)) return;
  if (Number(actor.member_id) !== memberId) {
    throw new ApiError(403, 'You can only access your own member record');
  }
}

async function loadMember(memberId) {
  const member = await membersRepository.findById(memberId);
  if (!member) throw new ApiError(404, `Member ${memberId} was not found`);
  return member;
}

// Two requests can pass the duplicate checks together; the database unique keys decide.
function translateDuplicate(error) {
  if (error?.code === 'ER_DUP_ENTRY') {
    return new ApiError(409, 'A member with this reg_no or email already exists');
  }
  return error;
}

async function listMembers({ page, limit, q, memberType, isActive }) {
  const { rows, total } = await membersRepository.findAll({
    limit,
    offset: (page - 1) * limit,
    q,
    memberType,
    isActive,
  });
  return { members: rows, meta: { page, limit, total, total_pages: Math.ceil(total / limit) } };
}

async function getMember(actor, memberId) {
  assertCanAccess(actor, memberId);
  return loadMember(memberId);
}

async function registerMember(actor, body) {
  const memberType = body.member_type || 'student';

  // Public callers may only create students. Staff need a librarian's token.
  if (memberType === 'staff') {
    if (!actor) throw new ApiError(401, 'Authentication required to register a staff member');
    if (!isLibrarian(actor)) throw new ApiError(403, 'Only a librarian can register a staff member');
  }

  if (await membersRepository.findByRegNo(body.reg_no)) {
    throw new ApiError(409, 'A member with this reg_no already exists');
  }
  if (await membersRepository.findByEmail(body.email)) {
    throw new ApiError(409, 'A member with this email already exists');
  }

  const passwordHash = body.password
    ? await bcrypt.hash(body.password, PASSWORD_SALT_ROUNDS)
    : undefined;

  try {
    return await membersRepository.create({
      regNo: body.reg_no,
      fullName: body.full_name,
      email: body.email,
      phone: body.phone,
      memberType,
      passwordHash,
    });
  } catch (error) {
    throw translateDuplicate(error);
  }
}

async function updateMember(actor, memberId, body) {
  assertCanAccess(actor, memberId);
  await loadMember(memberId);

  if (body.email) {
    const owner = await membersRepository.findByEmail(body.email);
    if (owner && owner.id !== memberId) {
      throw new ApiError(409, 'This email is already used by another member');
    }
  }

  try {
    return await membersRepository.update(memberId, body);
  } catch (error) {
    throw translateDuplicate(error);
  }
}

// Deactivating twice is harmless, so it returns the member unchanged.
async function deactivateMember(memberId) {
  const member = await loadMember(memberId);
  if (!member.is_active) return member;
  return membersRepository.setActive(memberId, false);
}

module.exports = { listMembers, getMember, registerMember, updateMember, deactivateMember };
