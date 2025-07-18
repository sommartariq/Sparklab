const {
  createFuelType,
  getAllFuelType,
  getFuelTypeById,
  updateFuelType,
  deletefuelType,
} = require("../modals/fueltypeModal");

// Create a new fuel type
const createfueltype = async (req, res) => {
  try {
    const { description, rate, gst, active } = req.body;

    if (!description || !rate || !gst || !["Y", "N"].includes(active)) {
      return res.status(400).json({ message: "Invalid input" });
    }

    const fueltype = await createFuelType(description, rate, gst, active);
    res
      .status(201)
      .json({ message: "Fuel Type created successfully", data: fueltype });
  } catch (err) {
    res.status(500).json({ message: "DB Error", error: err.message });
  }
};

// Get all fuel types
const getallfueltype = async (req, res) => {
  try {
    const fueltype = await getAllFuelType();
    res.json({
      message: "getAllFuelType fetched successfully",
      data: fueltype,
    });
  } catch (err) {
    res.status(500).json({ message: "DB Error", error: err.message });
  }
};

// Get a single fuel type by ID
const getfueltypebyid = async (req, res) => {
  try {
    const fueltype = await getFuelTypeById(req.params.id);
    if (!fueltype) {
      return res.status(404).json({ message: "Fuel Type not found" });
    }
    res.json({ message: "Fuel Type fetched successfully", data: fueltype });
  } catch (err) {
    res.status(500).json({ message: "DB Error", error: err.message });
  }
};

// Update a fuel type by ID
const updatefueltype = async (req, res) => {
  try {
    const { description, rate, gst, active } = req.body;

    if (!description || !rate || !gst || !["Y", "N"].includes(active)) {
      return res.status(400).json({ message: "Invalid input" });
    }

    const success = await updateFuelType(
      req.params.id,
      description,
      rate,
      gst,
      active
    );
    if (!success) {
      return res
        .status(404)
        .json({ message: "Fuel Type not found or not updated" });
    }

    res.json({ message: "Fuel Type updated successfully" });
  } catch (err) {
    res.status(500).json({ message: "DB Error", error: err.message });
  }
};

// Delete a fuel type by ID
const deletefueltype = async (req, res) => {
  try {
    const success = await deletefuelType(req.params.id);
    if (!success) {
      return res
        .status(404)
        .json({ message: "Fuel Type not found or not deleted" });
    }

    res.json({ message: "Fuel Type deleted successfully" });
  } catch (err) {
    res.status(500).json({ message: "DB Error", error: err.message });
  }
};

module.exports = {
  createfueltype,
  getallfueltype,
  getfueltypebyid,
  updatefueltype,
  deletefueltype,
};
