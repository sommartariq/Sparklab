const {
  assignFuelTypesToVendor,
  getFuelAssignmentsByVendor,
  getAllFuelAssignments,
} = require("../modals/assignmentModal");

// POST: Assign fuel types to a vendor
const assignFuelTypes = async (req, res) => {
  try {
    const { vendorId, assignments } = req.body;

    if (!vendorId || !Array.isArray(assignments) || assignments.length === 0) {
      return res.status(400).json({ message: "Invalid request data" });
    }

    // Validate each assignment
    for (const a of assignments) {
      if (
        !a.fuelTypeId ||
        !a.rate ||
        !a.effectiveDate ||
        !["Y", "N"].includes(a.active)
      ) {
        return res
          .status(400)
          .json({ message: "Invalid assignment format", data: a });
      }
    }

    await assignFuelTypesToVendor(vendorId, assignments);

    res.status(200).json({
      message: "Fuel types successfully assigned to vendor",
    });
  } catch (err) {
    console.error("Assign error:", err.message);
    res.status(500).json({
      message: "Server error assigning fuel types",
      error: err.message,
    });
  }
};

// GET: Fetch all fuel types assigned to a vendor
const getFuelAssignments = async (req, res) => {
  try {
    const vendorId = req.params.vendorId;

    if (!vendorId) {
      return res.status(400).json({ message: "Vendor ID required" });
    }

    const assignments = await getFuelAssignmentsByVendor(vendorId);

    res.status(200).json({
      message: "Fuel assignments fetched successfully",
      data: assignments,
    });
  } catch (err) {
    console.error("Fetch error:", err.message);
    res.status(500).json({
      message: "Server error fetching fuel assignments",
      error: err.message,
    });
  }
};

// GET: Fetch all fuel assignments across all vendors
const getAllFuelAssignmentsController = async (req, res) => {
  try {
    const assignments = await getAllFuelAssignments();
    res.status(200).json({
      message: "All fuel assignments fetched successfully",
      data: assignments,
    });
  } catch (err) {
    console.error("Fetch all error:", err.message);
    res.status(500).json({
      message: "Server error fetching all fuel assignments",
      error: err.message,
    });
  }
};

module.exports = {
  assignFuelTypes,
  getFuelAssignments,
  getAllFuelAssignmentsController,
};
