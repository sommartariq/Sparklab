const supplyLogModel = require("../modals/supplylog");
const dayjs = require("dayjs");
const fs = require("fs").promises;
const path = require("path");

// ✅ Create a new supply log
const createSupplyLog = async (req, res) => {
  try {
    const { date, invoicenumber, quantity, vendor_id, location_id, fueltype_id, fuel_rate, value, gst, gstAmount, totalValue, paid_amount } =
      req.body;

    const invoiceimage = req.files?.invoiceimage?.[0] ? `invoices/images/${req.files.invoiceimage[0].filename}` : null;

    const invoicepdf = req.files?.invoicepdf?.[0] ? `invoices/pdfs/${req.files.invoicepdf[0].filename}` : null;

    if (!invoiceimage && !invoicepdf) {
      return res.status(400).json({ error: "Either invoice image or PDF must be uploaded." });
    }

    const newLog = await supplyLogModel.createSupplyLog(
      date,
      invoicenumber,
      quantity,
      vendor_id,
      invoiceimage,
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

// ✅ Get all supply logs (date → DD MMM YYYY)
const getAllSupplyLogs = async (req, res) => {
  try {
    const logs = await supplyLogModel.getAllSupplyLogs();

    const formattedLogs = logs.map((log) => {
      if (log.date) {
        log.date = dayjs(log.date).format("DD MMM YYYY"); // 👈 Format applied
      }
      return log;
    });

    res.status(200).json({ data: formattedLogs });
  } catch (error) {
    console.error("Error fetching supply logs:", error);
    res.status(500).json({ error: "Failed to retrieve supply logs" });
  }
};

// ✅ Get a single supply log by ID (date → DD MMM YYYY)
const getSupplyLogById = async (req, res) => {
  try {
    const { id } = req.params;
    const log = await supplyLogModel.getSupplyLogById(id);

    if (!log) {
      return res.status(404).json({ error: "Supply log not found" });
    }

    if (log.date) {
      log.date = dayjs(log.date).format("DD MMM YYYY"); // 👈 Format applied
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
    const { date, invoicenumber, quantity, vendor_id, location_id, fueltype_id, fuel_rate, value, gst, gstAmount, totalValue, paid_amount } =
      req.body;

    const invoiceimage = req.files?.invoiceimage?.[0] ? `invoices/images/${req.files.invoiceimage[0].filename}` : null;

    const invoicepdf = req.files?.invoicepdf?.[0] ? `invoices/pdfs/${req.files.invoicepdf[0].filename}` : null;

    const updated = await supplyLogModel.updateSupplyLog(
      id,
      date,
      invoicenumber,
      quantity,
      vendor_id,
      invoiceimage,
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
      return res.status(404).json({ error: "Supply log not found or not updated" });
    }

    res.status(200).json({ message: "Supply log updated successfully" });
  } catch (error) {
    console.error("Error updating supply log:", error);
    res.status(500).json({ error: "Failed to update supply log" });
  }
};

// ✅ Delete supply log by ID (with file deletion)
const deleteSupplyLog = async (req, res) => {
  try {
    const { id } = req.params;

    const log = await supplyLogModel.getSupplyLogById(id);
    if (!log) {
      return res.status(404).json({ error: "Supply log not found" });
    }

    const filesToDelete = [];

    if (log.invoiceimage) {
      const imagePath = path.join(__dirname, "../public/storage/invoices/images", log.invoiceimage.split("/")[1]);
      filesToDelete.push(imagePath);
    }

    if (log.invoicepdf) {
      const pdfPath = path.join(__dirname, "../public/storage/invoices/pdfs", log.invoicepdf.split("/")[1]);
      filesToDelete.push(pdfPath);
    }

    for (const filePath of filesToDelete) {
      try {
        await fs.unlink(filePath);
        console.log(`Deleted file: ${filePath}`);
      } catch (err) {
        console.warn(`File not found or already deleted: ${filePath}`);
      }
    }

    await supplyLogModel.deleteSupplyLog(id);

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
      return res.status(404).json({ error: "Supply log not found or update failed" });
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
