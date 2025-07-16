const {
  createLocation,
  getAllLocation,
  getLocationById,
  updateLocation,
  deleteLocation,
} = require("../modals/locationModal");

// Create a new location
const createlocation = async (req, res) => {
  try {
    const { description, active } = req.body;

    if (!description || !["Y", "N"].includes(active)) {
      return res.status(400).json({ message: "Invalid input" });
    }

    const location = await createLocation(description, active);
    res.status(201).json({ message: "Location created successfully", data: location });
  } catch (err) {
    res.status(500).json({ message: "DB Error", error: err.message });
  }
};

// Get all location
const getalllocation = async (req, res) => {
  try {
    const location = await getAllLocation();
    res.json({ message: "Location fetched successfully", data: location });
  } catch (err) {
    res.status(500).json({ message: "DB Error", error: err.message });
  }
};

// Get a single location by ID
const getlocationbyid = async (req, res) => {
  try {
    const location = await getLocationById(req.params.id);
    if (!location) {
      return res.status(404).json({ message: "Location not found" });
    }
    res.json({ message: "Location fetched successfully", data: location });
  } catch (err) {
    res.status(500).json({ message: "DB Error", error: err.message });
  }
};

// Update a location by ID
const updatelocation = async (req, res) => {
  try {
    const { description, active } = req.body;

    if (!description || !["Y", "N"].includes(active)) {
      return res.status(400).json({ message: "Invalid input" });
    }

    const success = await updateLocation(req.params.id, description, active);
    if (!success) {
      return res.status(404).json({ message: "Location not found or not updated" });
    }

    res.json({ message: "Location updated successfully" });
  } catch (err) {
    res.status(500).json({ message: "DB Error", error: err.message });
  }
};

// Delete a location by ID
const deletelocation = async (req, res) => {
  try {
    const success = await deleteLocation(req.params.id);
    if (!success) {
      return res.status(404).json({ message: "Location not found or not deleted" });
    }

    res.json({ message: "Location deleted successfully" });
  } catch (err) {
    res.status(500).json({ message: "DB Error", error: err.message });
  }
};

module.exports = {
  createlocation,
  getalllocation,
  getlocationbyid,
  updatelocation,
  deletelocation,
};
