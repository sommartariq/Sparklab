const express = require("express");
const {
  assignFuelTypes,
  getFuelAssignments,
  getAllFuelAssignmentsController
} = require("../controllers/assignmentcontroller");

const router = express.Router();

// Assign fuel types to a vendor (POST)
router.post("/assign", assignFuelTypes);

// Get all assigned fuel types for a vendor (GET)
router.get("/assigned/:vendorId", getFuelAssignments);

// Get fuel assignments for all vendors
router.get("/assignments", getAllFuelAssignmentsController);

module.exports = router;
