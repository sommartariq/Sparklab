const {
  createRole,
  getAllRoles,
  getRoleById,
  updateRole,
  deleteRole,
  updatePermissionsInDB,
} = require("../modals/roleModal");

// Create a new role
const createrole = async (req, res) => {
  try {
    const { description, active } = req.body;

    if (!description || !["Y", "N"].includes(active)) {
      return res.status(400).json({ message: "Invalid input" });
    }

    const role = await createRole(description, active);
    res.status(201).json({ message: "Role created successfully", data: role });
  } catch (err) {
    res.status(500).json({ message: "DB Error", error: err.message });
  }
};

// Get all roles
const getallrole = async (req, res) => {
  try {
    const roles = await getAllRoles();
    res.json({ message: "Roles fetched successfully", data: roles });
  } catch (err) {
    res.status(500).json({ message: "DB Error", error: err.message });
  }
};

// Get a single role by ID
const getrolebyid = async (req, res) => {
  try {
    const role = await getRoleById(req.params.id);
    if (!role) {
      return res.status(404).json({ message: "Role not found" });
    }
    res.json({ message: "Role fetched successfully", data: role });
  } catch (err) {
    res.status(500).json({ message: "DB Error", error: err.message });
  }
};

// Update a role by ID
const updaterole = async (req, res) => {
  try {
    const { description, active } = req.body;

    if (!description || !["Y", "N"].includes(active)) {
      return res.status(400).json({ message: "Invalid input" });
    }

    const success = await updateRole(req.params.id, description, active);
    if (!success) {
      return res.status(404).json({ message: "Role not found or not updated" });
    }

    res.json({ message: "Role updated successfully" });
  } catch (err) {
    res.status(500).json({ message: "DB Error", error: err.message });
  }
};

// Delete a role by ID
const deleterole = async (req, res) => {
  try {
    const success = await deleteRole(req.params.id);
    if (!success) {
      return res.status(404).json({ message: "Role not found or not deleted" });
    }

    res.json({ message: "Role deleted successfully" });
  } catch (err) {
    res.status(500).json({ message: "DB Error", error: err.message });
  }
};

// Update permissions for a specific role
const updateRolePermissions = async (req, res) => {
  try {
    const roleId = req.params.id;
    const { permissions } = req.body;

    if (!permissions || typeof permissions !== 'object') {
      return res.status(400).json({ message: 'Invalid permissions input' });
    }

    const success = await updatePermissionsInDB(roleId, permissions);

    if (!success) {
      return res.status(500).json({ message: 'Permissions update failed' });
    }

    res.json({ message: 'Permissions updated successfully' });
  } catch (err) {
    res.status(500).json({ message: 'DB Error', error: err.message });
  }
};

// Get permissions for a specific role
const getRolePermissions = async (req, res) => {
  try {
    const roleId = req.params.id;

    const role = await getRoleById(roleId);

    if (!role) {
      return res.status(404).json({ message: "Role not found" });
    }

    // Return the parsed permissions object
    res.json({ message: "Permissions fetched successfully", data: role.permissions });
  } catch (err) {
    res.status(500).json({ message: "Server error", error: err.message });
  }
};


module.exports = {
  createrole,
  getallrole,
  getrolebyid,
  updaterole,
  deleterole,
  updateRolePermissions,
  getRolePermissions
};
