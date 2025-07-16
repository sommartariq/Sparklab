const db = require("../db");

// Create a new role
const createRole = async (description, active) => {
  const [result] = await db.query(
    "INSERT INTO roles (description, active) VALUES (?, ?)",
    [description, active]
  );
  return { id: result.insertId, description, active };
};

const getAllRoles = async () => {
  const [rows] = await db.query("SELECT * FROM roles");

  return rows.map((row) => {
    let permissions = {};
    
    if (row.permissions) {
      // Check if permissions is already an object or a string
      if (typeof row.permissions === 'string') {
        try {
          permissions = JSON.parse(row.permissions);
        } catch (err) {
          console.warn(
            `Failed to parse permissions string for role ID ${row.id}:`,
            row.permissions
          );
          permissions = {};
        }
      } else if (typeof row.permissions === 'object') {
        // It's already an object, use it directly
        permissions = row.permissions;
      } else {
        console.warn(
          `Unexpected permissions type for role ID ${row.id}:`,
          typeof row.permissions,
          row.permissions
        );
        permissions = {};
      }
    } else {
      console.warn(`⚠️ No permissions found for role ID ${row.id}.`);
    }

    return {
      ...row,
      permissions,
    };
  });
};

const getRoleById = async (id) => {
  const [rows] = await db.query("SELECT * FROM roles WHERE id = ?", [id]);
  const row = rows[0];
  
  if (!row) return null;

  let permissions = {};
  
  if (row.permissions) {
    if (typeof row.permissions === 'string') {
      try {
        permissions = JSON.parse(row.permissions);
      } catch (err) {
        console.warn(`Failed to parse permissions string for role ID ${row.id}:`, err);
        permissions = {};
      }
    } else if (typeof row.permissions === 'object') {
      permissions = row.permissions;
    } else {
      console.warn(`Unexpected permissions type for role ID ${row.id}:`, typeof row.permissions);
      permissions = {};
    }
  }

  return {
    ...row,
    permissions
  };
};

// Update a role by ID
const updateRole = async (id, description, active) => {
  const [result] = await db.query(
    "UPDATE roles SET description = ?, active = ? WHERE id = ?",
    [description, active, id]
  );
  return result.affectedRows > 0;
};

// Delete a role by ID
const deleteRole = async (id) => {
  const [result] = await db.query("DELETE FROM roles WHERE id = ?", [id]);
  return result.affectedRows > 0;
};

const updatePermissionsInDB = async (roleId, permissions) => {
  try {
    const permissionsJSON = JSON.stringify(permissions);
    const [result] = await db.query(
      "UPDATE roles SET permissions = ? WHERE id = ?",
      [permissionsJSON, roleId]
    );

    return result.affectedRows > 0;
  } catch (err) {
    console.error("Error updating permissions in roles table:", err);
    return false;
  }
};

module.exports = {
  createRole,
  getAllRoles,
  getRoleById,
  updateRole,
  deleteRole,
  updatePermissionsInDB,
};
