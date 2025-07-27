const express = require("express");
const router = express.Router();
const paymentLogController = require("../controllers/paymentlogcontroller");
const upload = require("../middleware/upload");

// Create payment log
router.post(
  "/create",
  upload.fields([
    { name: "chequeimage", maxCount: 1 },
    { name: "chequepdf", maxCount: 1 },
  ]),
  paymentLogController.createPaymentLog
);

// Get all payment logs
router.get("/get", paymentLogController.getAllPaymentLogs);

// Get a single payment log by ID
router.get("/get/:id", paymentLogController.getPaymentLogById);

// Update a payment log
router.put(
  "/edit/:id",
  upload.fields([
    { name: "chequeimage", maxCount: 1 },
    { name: "chequepdf", maxCount: 1 },
  ]),
  paymentLogController.updatePaymentLog
);

// Delete a payment log
router.delete("/delete/:id", paymentLogController.deletePaymentLog);

// Update approval status
router.put("/approve/:id", paymentLogController.updateApprovalStatus);

module.exports = router;
