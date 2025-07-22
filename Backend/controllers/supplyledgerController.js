const supplyLedgerModel = require("../modals/supplyledger");

// Create a new supply Ledger
const createLedger = async (req, res) => {
  try {
    const {
      date,
      invoicenumber,
      quantity,
      vendor_id,
      location_id,
      fueltype_id,
      fuel_rate,
      value,
      gst,
      gstAmount,
      totalValue,
      paid_amount,
    } = req.body;

    const newLog = await supplyLedgerModel.createSupplyLedger(
      date,
      invoicenumber,
      quantity,
      vendor_id,
      location_id,
      fueltype_id,
      fuel_rate,
      value,
      gst,
      gstAmount,
      totalValue,
      paid_amount || null
    );

    res.status(201).json({
      message: "Supply Ledger created successfully",
      data: newLog,
    });
  } catch (error) {
    console.error("Error creating supply Ledger:", error);
    res.status(500).json({ error: "Failed to create supply Ledger" });
  }
};

// Get all supply Ledger
const getAllLedger = async (req, res) => {
  try {
    const logs = await supplyLedgerModel.getAllSupplyLedger();
    res.status(200).json({ data: logs });
  } catch (error) {
    console.error("Error fetching supply Ledger:", error);
    res.status(500).json({ error: "Failed to retrieve supply Ledger" });
  }
};

// Get a single Ledger by ID
const getLedgerById = async (req, res) => {
  try {
    const { id } = req.params;
    const log = await supplyLedgerModel.getSupplyLedgerById(id);

    if (!log) {
      return res.status(404).json({ error: "Supply Ledger not found" });
    }

    res.status(200).json({ data: log });
  } catch (error) {
    console.error("Error fetching supply Ledger:", error);
    res.status(500).json({ error: "Failed to retrieve supply Ledger" });
  }
};

// Update supply Ledger by ID
const updateLedger = async (req, res) => {
  try {
    const { id } = req.params;
    const {
      date,
      invoicenumber,
      quantity,
      vendor_id,
      location_id,
      fueltype_id,
      fuel_rate,
      value,
      gst,
      gstAmount,
      totalValue,
      paid_amount,
    } = req.body;

    const updated = await supplyLedgerModel.updateSupplyLedger(
      id,
      date,
      invoicenumber,
      quantity,
      vendor_id,
      location_id,
      fueltype_id,
      fuel_rate,
      value,
      gst,
      gstAmount,
      totalValue,
      paid_amount|| null
    );

    if (!updated) {
      return res
        .status(404)
        .json({ error: "Supply Ledger not found or not updated" });
    }

    res.status(200).json({ message: "Supply Ledger updated successfully" });
  } catch (error) {
    console.error("Error updating supply Ledger:", error);
    res.status(500).json({ error: "Failed to update supply Ledger" });
  }
};

// Delete supply Ledger by ID
const deleteLedger = async (req, res) => {
  try {
    const { id } = req.params;
    const deleted = await supplyLedgerModel.deleteSupplyLedger(id);

    if (!deleted) {
      return res.status(404).json({ error: "Supply Ledger not found" });
    }

    res.status(200).json({ message: "Supply Ledger deleted successfully" });
  } catch (error) {
    console.error("Error deleting supply Ledger:", error);
    res.status(500).json({ error: "Failed to delete supply Ledger" });
  }
};

// Update approval status
const updateStatus = async (req, res) => {
  try {
    const { id } = req.params;
    const { isApproved } = req.body;

    const updated = await supplyLedgerModel.updateApprovalStatus(id, isApproved);

    if (!updated) {
      return res
        .status(404)
        .json({ error: "Supply Ledger not found or update failed" });
    }

    res.status(200).json({ message: "Approval status updated successfully" });
  } catch (error) {
    console.error("Error updating approval status:", error);
    res.status(500).json({ error: "Failed to update approval status" });
  }
};

module.exports = {
  createLedger,
  getAllLedger,
  getLedgerById,
  updateLedger,
  deleteLedger,
  updateStatus,
};
