const db = require("../db");

// Find a user by email
const findUserByEmail = async (email) => {
  const [rows] = await db.query(
    "SELECT id, email, password, role_id, location_id FROM users WHERE email = ?",
    [email]
  );
  return rows[0];
};

// Create a new user with location and role IDs
const createUser = async (email, username, password, roleId, locationId) => {
  const [result] = await db.query(
    `INSERT INTO users (email, username, password, role_id, location_id)
     VALUES (?, ?, ?, ?, ?)`,
    [email, username, password, roleId, locationId]
  );
  return {
    id: result.insertId,
    email,
    username,
    role_id: roleId,
    location_id: locationId,
  };
};

const getAllUsers = async () => {
  const [rows] = await db.query(`
    SELECT 
      users.id,
      users.email,
      users.username,
      users.role_id,
      roles.description AS role_description,
      users.location_id,
      locations.description AS location_description
    FROM users
    JOIN roles ON users.role_id = roles.id
    JOIN locations ON users.location_id = locations.id
  `);
  return rows;
};

const getUserById = async (id) => {
  const [rows] = await db.query(`
    SELECT 
      users.id,
      users.email,
      users.username,
      users.role_id,
      roles.description AS role_description,
      users.location_id,
      locations.description AS location_description
    FROM users
    JOIN roles ON users.role_id = roles.id
    JOIN locations ON users.location_id = locations.id
    WHERE users.id = ?
  `, [id]);
  return rows[0];
};

const updateUser = async (id, fields) => {
  const updates = [];
  const values = [];

  for (const key in fields) {
    updates.push(`${key} = ?`);
    values.push(fields[key]);
  }

  if (updates.length === 0) return null;

  values.push(id); // For WHERE clause

  await db.query(`UPDATE users SET ${updates.join(", ")} WHERE id = ?`, values);

  return getUserById(id);
};

const deleteUser = async (id) => {
  const [result] = await db.query("DELETE FROM users WHERE id = ?", [id]);
  return result.affectedRows > 0;
};

module.exports = {
  findUserByEmail,
  createUser,
  getAllUsers,
  getUserById,
  updateUser,
  deleteUser,
};
