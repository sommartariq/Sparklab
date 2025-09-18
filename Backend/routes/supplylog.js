const express = require("express");
const router = express.Router();
const supplyLogController = require("../controllers/supplylogcontroller");
const upload = require("../middleware/upload");

router.post(
  "/create",
  upload.fields([
    { name: "invoiceimage", maxCount: 1 },
    { name: "invoicepdf", maxCount: 1 },
  ]),
  supplyLogController.createSupplyLog
);

router.get("/get", supplyLogController.getAllSupplyLogs);

router.get("/get/:id", supplyLogController.getSupplyLogById);

router.put(
  "/edit/:id",
  upload.fields([
    { name: "invoiceimage", maxCount: 1 },
    { name: "invoicepdf", maxCount: 1 },
  ]),
  supplyLogController.updateSupplyLog
);

router.delete("/delete/:id", supplyLogController.deleteSupplyLog);

router.put("/approve/:id", supplyLogController.updateStatus);

module.exports = router;
