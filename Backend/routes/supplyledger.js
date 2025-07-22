const express = require("express");
const router = express.Router();
const supplyLedgerController = require("../controllers/supplyledgerController");

// Create ledger – no upload middleware needed now
router.post("/create/ledger", supplyLedgerController.createLedger);

// Get all ledgers
router.get("/get/ledger", supplyLedgerController.getAllLedger);

// Get single ledger by ID
router.get("/get/ledger/:id", supplyLedgerController.getLedgerById);

// Update ledger – no upload middleware needed
router.put("/edit/ledger/:id", supplyLedgerController.updateLedger);

// Delete ledger
router.delete("/delete/ledger/:id", supplyLedgerController.deleteLedger);

// Update approval status
router.put("/approve/ledger/:id", supplyLedgerController.updateStatus);

module.exports = router;
