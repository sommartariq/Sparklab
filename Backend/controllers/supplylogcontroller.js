const supplyLogModel = require("../modals/supplylog");

// ✅ Create a new supply log
const createSupplyLog = async (req, res) => {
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

    const vehiclephoto = req.files?.vehiclephoto?.[0]
      ? `vehiclephoto/${req.files.vehiclephoto[0].filename}`
      : null;

    const invoicepdf = req.files?.invoicepdf?.[0]
      ? `invoicepdf/${req.files.invoicepdf[0].filename}`
      : null;

    const newLog = await supplyLogModel.createSupplyLog(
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
      paid_amount || null
    );

    res.status(201).json({
      message: "Supply log created successfully",
      data: newLog,
    });
  } catch (error) {
    console.error("Error creating supply log:", error);
    res.status(500).json({ error: "Failed to create supply log" });
  }
};

// ✅ Get all supply logs
const getAllSupplyLogs = async (req, res) => {
  try {
    const logs = await supplyLogModel.getAllSupplyLogs();
    res.status(200).json({ data: logs });
  } catch (error) {
    console.error("Error fetching supply logs:", error);
    res.status(500).json({ error: "Failed to retrieve supply logs" });
  }
};

// ✅ Get a single supply log by ID
const getSupplyLogById = async (req, res) => {
  try {
    const { id } = req.params;
    const log = await supplyLogModel.getSupplyLogById(id);

    if (!log) {
      return res.status(404).json({ error: "Supply log not found" });
    }

    res.status(200).json({ data: log });
  } catch (error) {
    console.error("Error fetching supply log:", error);
    res.status(500).json({ error: "Failed to retrieve supply log" });
  }
};

// ✅ Update supply log by ID
const updateSupplyLog = async (req, res) => {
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

    const vehiclephoto = req.files?.vehiclephoto?.[0]
      ? `vehiclephoto/${req.files.vehiclephoto[0].filename}`
      : null;

    const invoicepdf = req.files?.invoicepdf?.[0]
      ? `invoicepdf/${req.files.invoicepdf[0].filename}`
      : null;

    const updated = await supplyLogModel.updateSupplyLog(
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
      paid_amount || null
    );

    if (!updated) {
      return res
        .status(404)
        .json({ error: "Supply log not found or not updated" });
    }

    res.status(200).json({ message: "Supply log updated successfully" });
  } catch (error) {
    console.error("Error updating supply log:", error);
    res.status(500).json({ error: "Failed to update supply log" });
  }
};

// ✅ Delete supply log by ID
const deleteSupplyLog = async (req, res) => {
  try {
    const { id } = req.params;
    const deleted = await supplyLogModel.deleteSupplyLog(id);

    if (!deleted) {
      return res.status(404).json({ error: "Supply log not found" });
    }

    res.status(200).json({ message: "Supply log deleted successfully" });
  } catch (error) {
    console.error("Error deleting supply log:", error);
    res.status(500).json({ error: "Failed to delete supply log" });
  }
};

// ✅ Update approval status
const updateStatus = async (req, res) => {
  try {
    const { id } = req.params;
    const { isApproved } = req.body;

    const updated = await supplyLogModel.updateApprovalStatus(id, isApproved);

    if (!updated) {
      return res
        .status(404)
        .json({ error: "Supply log not found or update failed" });
    }

    res.status(200).json({ message: "Approval status updated successfully" });
  } catch (error) {
    console.error("Error updating approval status:", error);
    res.status(500).json({ error: "Failed to update approval status" });
  }
};

module.exports = {
  createSupplyLog,
  getAllSupplyLogs,
  getSupplyLogById,
  updateSupplyLog,
  deleteSupplyLog,
  updateStatus,
};
