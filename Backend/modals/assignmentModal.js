const db = require("../db");

// Assign fuel types to a vendor (with rate, effective date, active)
const assignFuelTypesToVendor = async (vendorId, assignments) => {
  const conn = db;
  await conn.beginTransaction();

  try {
    // Remove previous assignments
    await conn.query("DELETE FROM fueltypeassignments WHERE vendor_id = ?", [
      vendorId,
    ]);

    // Insert new assignments
    for (const a of assignments) {
      const { fuelTypeId, rate, effectiveDate, active } = a;

      await conn.query(
        `INSERT INTO fueltypeassignments 
         (vendor_id, fueltype_id, rate, effective_date, active) 
         VALUES (?, ?, ?, ?, ?)`,
        [vendorId, fuelTypeId, rate, effectiveDate, active]
      );
    }

    await conn.commit();
    return true;
  } catch (err) {
    await conn.rollback();
    throw err;
  }
};

// Get all fuel assignments for a vendor
const getFuelAssignmentsByVendor = async (vendorId) => {
  const [rows] = await db.query(
    `SELECT 
        vfa.id,
        vfa.vendor_id,
        vfa.fueltype_id,
        ft.description as fueltype_description,
        vfa.rate,
        vfa.effective_date,
        vfa.active
     FROM fueltypeassignments vfa
     JOIN fueltypes ft ON vfa.fueltype_id = ft.id
     WHERE vfa.vendor_id = ?`,
    [vendorId]
  );
  return rows;
};

// Get all fuel assignments for all vendors
const getAllFuelAssignments = async () => {
  const [rows] = await db.query(
    `SELECT 
        vfa.id,
        vfa.vendor_id,
        v.description AS vendor_description,
        vfa.fueltype_id,
        ft.description AS fueltype_description,
        vfa.rate,
        vfa.effective_date,
        vfa.active
     FROM fueltypeassignments vfa
     JOIN fueltypes ft ON vfa.fueltype_id = ft.id
     JOIN vendors v ON vfa.vendor_id = v.id`
  );
  return rows;
};

module.exports = {
  assignFuelTypesToVendor,
  getFuelAssignmentsByVendor,
  getAllFuelAssignments,
};
