const db = require("../db");

// Create a new Payment Log
const createPaymentLog = async (
  date,
  chequeno,
  vendor_id,
  chequeamount,
  chequeImage,
  chequePdf
) => {
  const [result] = await db.query(
    `INSERT INTO paymentlog 
     (date, chequeno, vendor_id, chequeamount, chequeImage, chequePdf)
     VALUES (?, ?, ?, ?, ?, ?)`,
    [date, chequeno, vendor_id, chequeamount, chequeImage, chequePdf]
  );
  return {
    id: result.insertId,
    date,
    chequeno,
    vendor_id,
    chequeamount,
    chequeImage,
    chequePdf,
  };
};

// Get all Payment Logs
const getAllPaymentLogs = async () => {
  const [rows] = await db.query(`
    SELECT p.*, 
           v.description AS vendor_description,
    FROM supplylog p
    LEFT JOIN vendors v ON s.vendor_id = v.id
  `);
  return rows;
};

// Get a single Payment Log by ID
const getPaymentLogById = async (id) => {
  const [rows] = await db.query(`SELECT * FROM paymentlog WHERE id = ?`, [id]);
  return rows[0] || null;
};

// Update a Payment Log
const updatePaymentLog = async (
  id,
  date,
  chequeno,
  vendor_id,
  chequeamount,
  chequeImage,
  chequePdf
) => {
  const [result] = await db.query(
    `UPDATE paymentlog 
     SET date = ?, chequeno = ?, vendor_id = ?, chequeamount = ?, chequeImage = ?, chequePdf = ?
     WHERE id = ?`,
    [date, chequeno, vendor_id, chequeamount, chequeImage, chequePdf, id]
  );
  return result.affectedRows > 0;
};

// Delete a Payment Log
const deletePaymentLog = async (id) => {
  const [result] = await db.query(`DELETE FROM paymentlog WHERE id = ?`, [id]);
  return result.affectedRows > 0;
};

// Update Approval Status
const updatePaymentApprovalStatus = async (id, isApproved) => {
  const [result] = await db.query(
    `UPDATE paymentlog SET isApproved = ? WHERE id = ?`,
    [isApproved, id]
  );
  return result.affectedRows > 0;
};

module.exports = {
  createPaymentLog,
  getAllPaymentLogs,
  getPaymentLogById,
  updatePaymentLog,
  deletePaymentLog,
  updatePaymentApprovalStatus,
};
