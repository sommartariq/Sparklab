const db = require('../db');

// Create a new vendor
const createVendor = async (description, active) => {
  const [result] = await db.query(
    'INSERT INTO vendors (description, active) VALUES (?, ?)',
    [description, active]
  );
  return { id: result.insertId, description, active };
};

// Get all Vendor
const getAllVendor = async () => {
  const [rows] = await db.query('SELECT * FROM vendors');
  return rows;
};

// Get a vendor by ID
const getVendorById = async (id) => {
  const [rows] = await db.query('SELECT * FROM vendor WHERE id = ?', [id]);
  return rows[0];
};

// Update a vendor by ID
const updateVendor = async (id, description, active) => {
  const [result] = await db.query(
    'UPDATE vendors SET description = ?, active = ? WHERE id = ?',
    [description, active, id]
  );
  return result.affectedRows > 0;
};

// Delete a vendor by ID
const deleteVendor = async (id) => {
  const [result] = await db.query('DELETE FROM vendors WHERE id = ?', [id]);
  return result.affectedRows > 0;
};

module.exports = {
  createVendor,
  getAllVendor,
  getVendorById,
  updateVendor,
  deleteVendor,
};
