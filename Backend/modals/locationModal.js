const db = require('../db');

// Create a new location
const createLocation = async (description, active) => {
  const [result] = await db.query(
    'INSERT INTO locations (description, active) VALUES (?, ?)',
    [description, active]
  );
  return { id: result.insertId, description, active };
};

// Get all location
const getAllLocation = async () => {
  const [rows] = await db.query('SELECT * FROM locations');
  return rows;
};

// Get a location by ID
const getLocationById = async (id) => {
  const [rows] = await db.query('SELECT * FROM location WHERE id = ?', [id]);
  return rows[0];
};

// Update a location by ID
const updateLocation = async (id, description, active) => {
  const [result] = await db.query(
    'UPDATE locations SET description = ?, active = ? WHERE id = ?',
    [description, active, id]
  );
  return result.affectedRows > 0;
};

// Delete a location by ID
const deleteLocation = async (id) => {
  const [result] = await db.query('DELETE FROM locations WHERE id = ?', [id]);
  return result.affectedRows > 0;
};

module.exports = {
  createLocation,
  getAllLocation,
  getLocationById,
  updateLocation,
  deleteLocation,
};
