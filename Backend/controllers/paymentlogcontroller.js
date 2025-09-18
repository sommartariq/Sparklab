const paymentLogModel = require("../modals/paymentlogModal");
const dayjs = require("dayjs");
const fs = require("fs").promises;
const path = require("path");

// ✅ Create a new payment log
const createPaymentLog = async (req, res) => {
  try {
    const { date, chequeno, vendor_id, chequeamount } = req.body;

    const chequeImage = req.files?.chequeimage?.[0] ? `cheque/images/${req.files.chequeimage[0].filename}` : null;

    const chequePdf = req.files?.chequepdf?.[0] ? `cheque/pdfs/${req.files.chequepdf[0].filename}` : null;

    const newId = await paymentLogModel.createPaymentLog(date, chequeno, vendor_id, chequeamount, chequeImage, chequePdf || null);

    res.status(201).json({
      message: "Payment log created successfully",
      data: { id: newId },
    });
  } catch (error) {
    console.error("Error creating payment log:", error);
    res.status(500).json({ error: "Failed to create payment log" });
  }
};

// ✅ Get all payment logs (format date → DD MMM YYYY)
const getAllPaymentLogs = async (req, res) => {
  try {
    const logs = await paymentLogModel.getAllPaymentLogs();

    const formattedLogs = logs.map((log) => {
      if (log.date) {
        log.date = dayjs(log.date).format("DD MMM YYYY"); // 👈 Format applied
      }
      return log;
    });

    res.status(200).json({ data: formattedLogs });
  } catch (error) {
    console.error("Error fetching payment logs:", error);
    res.status(500).json({ error: "Failed to retrieve payment logs" });
  }
};

// ✅ Get a payment log by ID (format date → DD MMM YYYY)
const getPaymentLogById = async (req, res) => {
  try {
    const { id } = req.params;
    const log = await paymentLogModel.getPaymentLogById(id);

    if (!log) {
      return res.status(404).json({ error: "Payment log not found" });
    }

    if (log.date) {
      log.date = dayjs(log.date).format("DD MMM YYYY"); // 👈 Format applied
    }

    res.status(200).json({ data: log });
  } catch (error) {
    console.error("Error fetching payment log:", error);
    res.status(500).json({ error: "Failed to retrieve payment log" });
  }
};

// ✅ Update a payment log
const updatePaymentLog = async (req, res) => {
  try {
    const { id } = req.params;
    const { date, chequeno, vendor_id, chequeamount } = req.body;

    const chequeImage = req.files?.chequeimage?.[0] ? `cheque/images/${req.files.chequeimage[0].filename}` : null;

    const chequePdf = req.files?.chequepdf?.[0] ? `cheque/pdfs/${req.files.chequepdf[0].filename}` : null;

    const updated = await paymentLogModel.updatePaymentLog(id, date, chequeno, vendor_id, chequeamount, chequeImage, chequePdf);

    if (!updated) {
      return res.status(404).json({ error: "Payment log not found or not updated" });
    }

    res.status(200).json({ message: "Payment log updated successfully" });
  } catch (error) {
    console.error("Error updating payment log:", error);
    res.status(500).json({ error: "Failed to update payment log" });
  }
};

// ✅ Delete a payment log (also delete files if exist)
const deletePaymentLog = async (req, res) => {
  try {
    const { id } = req.params;

    const log = await paymentLogModel.getPaymentLogById(id);
    if (!log) {
      return res.status(404).json({ error: "Payment log not found" });
    }

    const filesToDelete = [];

    if (log.chequeImage) {
      const imagePath = path.join(__dirname, "../public/storage/cheque/images", log.chequeImage.split("/")[1]);
      filesToDelete.push(imagePath);
    }

    if (log.chequePdf) {
      const pdfPath = path.join(__dirname, "../public/storage/cheque/pdfs", log.chequePdf.split("/")[1]);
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

    await paymentLogModel.deletePaymentLog(id);

    res.status(200).json({ message: "Payment log deleted successfully" });
  } catch (error) {
    console.error("Error deleting payment log:", error);
    res.status(500).json({ error: "Failed to delete payment log" });
  }
};

// ✅ Update approval status
const updateApprovalStatus = async (req, res) => {
  try {
    const { id } = req.params;
    const { isApproved } = req.body;

    const updated = await paymentLogModel.updatePaymentApprovalStatus(id, isApproved);

    if (!updated) {
      return res.status(404).json({ error: "Payment log not found or update failed" });
    }

    res.status(200).json({ message: "Approval status updated successfully" });
  } catch (error) {
    console.error("Error updating approval status:", error);
    res.status(500).json({ error: "Failed to update approval status" });
  }
};

module.exports = {
  createPaymentLog,
  getAllPaymentLogs,
  getPaymentLogById,
  updatePaymentLog,
  deletePaymentLog,
  updateApprovalStatus,
};
