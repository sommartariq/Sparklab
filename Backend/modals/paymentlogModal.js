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
  // Insert the payment record
  const [result] = await db.query(
    `INSERT INTO paymentlog 
     (date, chequeno, vendor_id, chequeamount, chequeImage, chequePdf)
     VALUES (?, ?, ?, ?, ?, ?)`,
    [date, chequeno, vendor_id, chequeamount, chequeImage, chequePdf]
  );

  // Update the corresponding paid_amount in supplylog
  await db.query(
    `UPDATE supplylog 
     SET paid_amount = IFNULL(paid_amount, 0) + ?
     WHERE vendor_id = ? AND DATE(date) = DATE(?)`,
    [chequeamount, vendor_id, date]
  );
  
    await db.query(
    `UPDATE supplyledger 
     SET paid_amount = IFNULL(paid_amount, 0) + ?
     WHERE vendor_id = ? AND DATE(date) = DATE(?)`,
    [chequeamount, vendor_id, date]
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
           v.description AS vendor_description
    FROM paymentlog p
    LEFT JOIN vendors v ON p.vendor_id = v.id
  `);
  return rows;
};

// Get a single Payment Log by ID
const getPaymentLogById = async (id) => {
  const [rows] = await db.query(
    `SELECT * FROM paymentlog WHERE id = ?`,
    [id]
  );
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
  const conn = await db.getConnection();
  await conn.beginTransaction();

  try {
    // Step 1: Get old chequeamount, vendor_id, and date
    const [oldRows] = await conn.query(
      `SELECT chequeamount, vendor_id, date FROM paymentlog WHERE id = ?`,
      [id]
    );

    if (oldRows.length === 0) {
      await conn.rollback();
      return false; // No record found
    }

    const oldAmount = oldRows[0].chequeamount;
    const oldDate = oldRows[0].date;
    const oldVendorId = oldRows[0].vendor_id;

    // Step 2: Subtract old amount from supplylog
    await conn.query(
      `UPDATE supplylog
       SET paid_amount = IFNULL(paid_amount, 0) - ?
       WHERE vendor_id = ? AND DATE(date) = DATE(?)`,
      [oldAmount, oldVendorId, oldDate]
    );
    
    await conn.query(
      `UPDATE supplyledger
       SET paid_amount = IFNULL(paid_amount, 0) - ?
       WHERE vendor_id = ? AND DATE(date) = DATE(?)`,
      [oldAmount, oldVendorId, oldDate]
    );
    
    

    // Step 3: Update paymentlog with new data
    await conn.query(
      `UPDATE paymentlog 
       SET date = ?, chequeno = ?, vendor_id = ?, chequeamount = ?, chequeImage = ?, chequePdf = ?
       WHERE id = ?`,
      [date, chequeno, vendor_id, chequeamount, chequeImage, chequePdf, id]
    );

    // Step 4: Add new amount to supplylog
    await conn.query(
      `UPDATE supplylog
       SET paid_amount = IFNULL(paid_amount, 0) + ?
       WHERE vendor_id = ? AND DATE(date) = DATE(?)`,
      [chequeamount, vendor_id, date]
    );
    
    await conn.query(
      `UPDATE supplyledger
       SET paid_amount = IFNULL(paid_amount, 0) + ?
       WHERE vendor_id = ? AND DATE(date) = DATE(?)`,
      [chequeamount, vendor_id, date]
    );

    await conn.commit();
    return true;
  } catch (err) {
    console.error("Update payment error:", err);
    await conn.rollback();
    return false;
  } finally {
    conn.release();
  }
};

// Delete a Payment Log
const deletePaymentLog = async (id) => {
  const [result] = await db.query(
    `DELETE FROM paymentlog WHERE id = ?`,
    [id]
  );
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
