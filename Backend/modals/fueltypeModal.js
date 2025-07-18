const db = require("../db");

// Create a new fuel type
const createFuelType = async (description, rate, gst, active) => {
  const [result] = await db.query(
    "INSERT INTO fueltypes (description, rate, gst, active) VALUES (?, ?, ?, ?)",
    [description, rate, gst, active]
  );
  return { id: result.insertId, description, rate, gst, active };
};

// Get all fuel type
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
const updateFuelType = async (id, description, rate, gst, active) => {
  const [result] = await db.query(
    "UPDATE fueltypes SET description = ?, rate = ? , gst = ?, active = ? WHERE id = ?",
    [description, rate, gst, active, id]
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
