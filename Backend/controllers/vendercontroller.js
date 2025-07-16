const {
  createVendor,
  getAllVendor,
  getVendorById,
  updateVendor,
  deleteVendor,
} = require("../modals/vendorModal");

// Create a new vendor
const createvendor = async (req, res) => {
  try {
    const { description, active } = req.body;

    if (!description || !["Y", "N"].includes(active)) {
      return res.status(400).json({ message: "Invalid input" });
    }

    const vendor = await createVendor(description, active);
    res.status(201).json({ message: "Vendor created successfully", data: vendor });
  } catch (err) {
    res.status(500).json({ message: "DB Error", error: err.message });
  }
};

// Get all vendor
const getallvendor = async (req, res) => {
  try {
    const vendor = await getAllVendor();
    res.json({ message: "Vendor fetched successfully", data: vendor });
  } catch (err) {
    res.status(500).json({ message: "DB Error", error: err.message });
  }
};

// Get a single vendor by ID
const getvendorbyid = async (req, res) => {
  try {
    const vendor = await getVendorById(req.params.id);
    if (!vendor) {
      return res.status(404).json({ message: "vendor not found" });
    }
    res.json({ message: "Vendor fetched successfully", data: vendor });
  } catch (err) {
    res.status(500).json({ message: "DB Error", error: err.message });
  }
};

// Update a vendor by ID
const updatevendor = async (req, res) => {
  try {
    const { description, active } = req.body;

    if (!description || !["Y", "N"].includes(active)) {
      return res.status(400).json({ message: "Invalid input" });
    }

    const success = await updateVendor(req.params.id, description, active);
    if (!success) {
      return res.status(404).json({ message: "Vendor not found or not updated" });
    }

    res.json({ message: "Vendor updated successfully" });
  } catch (err) {
    res.status(500).json({ message: "DB Error", error: err.message });
  }
};

// Delete a vendor by ID
const deletevendor = async (req, res) => {
  try {
    const success = await deleteVendor(req.params.id);
    if (!success) {
      return res.status(404).json({ message: "Vendor not found or not deleted" });
    }

    res.json({ message: "Vendor deleted successfully" });
  } catch (err) {
    res.status(500).json({ message: "DB Error", error: err.message });
  }
};

module.exports = {
  createvendor,
  getallvendor,
  getvendorbyid,
  updatevendor,
  deletevendor,
};
