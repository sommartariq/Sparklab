const db = require("../db");

// Create a new Supply Log
const createSupplyLog = async (
  date,
  invoicenumber,
  quantity,
  vendor_id,
  vehiclephoto,
  invoicepdf,
  location_id,
  fueltype_id,
  fuel_rate,
  value,
  gst,
  gstAmount,
  totalValue,
  paid_amount
) => {
  const [result] = await db.query(
    `INSERT INTO supplylog 
     (date, invoicenumber, quantity, vendor_id, vehiclephoto, invoicepdf, location_id, fueltype_id, fuel_rate, value, gst, gstAmount, totalValue, paid_amount)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
    [
      date,
      invoicenumber,
      quantity,
      vendor_id,
      vehiclephoto,
      invoicepdf,
      location_id,
      fueltype_id,
      fuel_rate,
      value,
      gst,
      gstAmount,
      totalValue,
      paid_amount,
    ]
  );

  return {
    id: result.insertId,
    date,
    invoicenumber,
    quantity,
    vendor_id,
    vehiclephoto,
    invoicepdf,
    location_id,
    fueltype_id,
    fuel_rate,
    value,
    gst,
    gstAmount,
    totalValue,
    paid_amount,
  };
};

// Get all supply logs
const getAllSupplyLogs = async () => {
  const [rows] = await db.query(`
    SELECT s.*, 
           v.description AS vendor_description,
           l.description AS location_description,
           f.description AS fueltype_description,
           f.rate AS fueltype_rate
    FROM supplylog s
    LEFT JOIN vendors v ON s.vendor_id = v.id
    LEFT JOIN locations l ON s.location_id = l.id
    LEFT JOIN fueltypes f ON s.fueltype_id = f.id
  `);
  return rows.map((row) => ({
    ...row,
    fuel_rate: row.fuel_rate !== null ? row.fuel_rate.toString() : null,
    value: row.value !== null ? row.value.toString() : null,
    gst: row.gst !== null ? row.gst.toString() : null,
    gstAmount: row.gstAmount !== null ? row.gstAmount.toString() : null,
    totalValue: row.totalValue !== null ? row.totalValue.toString() : null,
    paid_amount: row.paid_amount !== null ? row.paid_amount.toString() : null,
  }));
};

// Get a supply log by ID
const getSupplyLogById = async (id) => {
  const [rows] = await db.query(
    `
    SELECT s.*, 
           v.description AS vendor_description,
           l.description AS location_description,
           f.description AS fueltype_description,
           f.rate AS fueltype_rate
    FROM supplylog s
    LEFT JOIN vendors v ON s.vendor_id = v.id
    LEFT JOIN locations l ON s.location_id = l.id
    LEFT JOIN fueltypes f ON s.fueltype_id = f.id
    WHERE s.id = ?
  `,
    [id]
  );

  if (!rows[0]) return null;

  const row = rows[0];

  return {
    ...row,
    fuel_rate: row.fuel_rate !== null ? row.fuel_rate.toString() : null,
    value: row.value !== null ? row.value.toString() : null,
    gst: row.gst !== null ? row.gst.toString() : null,
    gstAmount: row.gstAmount !== null ? row.gstAmount.toString() : null,
    totalValue: row.totalValue !== null ? row.totalValue.toString() : null,
    paid_amount: row.paid_amount !== null ? row.paid_amount.toString() : null,
  };
};

// Update a supply log
const updateSupplyLog = async (
  id,
  date,
  invoicenumber,
  quantity,
  vendor_id,
  vehiclephoto,
  invoicepdf,
  location_id,
  fueltype_id,
  fuel_rate,
  value,
  gst,
  gstAmount,
  totalValue,
  paid_amount
) => {
  const [result] = await db.query(
    `UPDATE supplylog 
     SET date = ?, invoicenumber = ?, quantity = ?, vendor_id = ?, 
         vehiclephoto = ?, invoicepdf = ?, location_id = ?, fueltype_id = ?, 
         fuel_rate = ?, value = ?, gst = ?, gstAmount = ?, totalValue = ?, paid_amount = ?
     WHERE id = ?`,
    [
      date,
      invoicenumber,
      quantity,
      vendor_id,
      vehiclephoto,
      invoicepdf,
      location_id,
      fueltype_id,
      fuel_rate,
      value,
      gst,
      gstAmount,
      totalValue,
      paid_amount,
      id,
    ]
  );

  return result.affectedRows > 0;
};

// Delete a supply log
const deleteSupplyLog = async (id) => {
  const [result] = await db.query("DELETE FROM supplylog WHERE id = ?", [id]);
  return result.affectedRows > 0;
};

// Update approval status
const updateApprovalStatus = async (id, isApproved) => {
  const [result] = await db.query(
    "UPDATE supplylog SET isApproved = ? WHERE id = ?",
    [isApproved, id]
  );
  return result.affectedRows > 0;
};

module.exports = {
  createSupplyLog,
  getAllSupplyLogs,
  getSupplyLogById,
  updateSupplyLog,
  deleteSupplyLog,
  updateApprovalStatus,
};
