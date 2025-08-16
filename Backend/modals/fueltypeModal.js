const db = require("../db");

// Create a new fuel type
const createFuelType = async (description, rate, active) => {
  const [result] = await db.query(
    "INSERT INTO fueltypes (description, rate, active) VALUES (?, ?, ?)",
    [description, rate, active]
  );
  return { id: result.insertId, description, rate, active };
};

// Get all fuel types
const getAllFuelType = async () => {
  const [rows] = await db.query("SELECT * FROM fueltypes");
  return rows;
};

// Get a fuel type by ID
const getFuelTypeById = async (id) => {
  const [rows] = await db.query("SELECT * FROM fueltypes WHERE id = ?", [id]);
  return rows[0];
};

// Update a fuel type by ID
const updateFuelType = async (id, description, rate, active) => {
  const [result] = await db.query(
    "UPDATE fueltypes SET description = ?, rate = ?, active = ? WHERE id = ?",
    [description, rate, active, id]
  );
  return result.affectedRows > 0;
};

// Delete a fuel type by ID
const deletefuelType = async (id) => {
  const [result] = await db.query("DELETE FROM fueltypes WHERE id = ?", [id]);
  return result.affectedRows > 0;
};

module.exports = {
  createFuelType,
  getAllFuelType,
  getFuelTypeById,
  updateFuelType,
  deletefuelType,
};
