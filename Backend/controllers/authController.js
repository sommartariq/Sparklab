const bcrypt = require("bcrypt");
const jwt = require("jsonwebtoken");
const { findUserByEmail, createUser, getAllUsers, getUserById, updateUser, deleteUser } = require("../modals/userModal"); // Add createUser to modal

const loginUser = async (req, res) => {
  const { email, password } = req.body;

  console.log("Login attempt:", email); // Log email received for login

  try {
    // Check if user exists in the database
    const user = await findUserByEmail(email);
    if (!user) {
      console.log("User not found:", email); // Log if user is not found
      return res.status(404).json({ message: "User not found" });
    }

    // Compare the hashed password with the stored password
    const isMatch = await bcrypt.compare(password, user.password);
    if (!isMatch) {
      console.log("Invalid password for user:", email); // Log invalid password attempt
      return res.status(400).json({ message: "Invalid credentials" });
    }
    console.log(process.env.JWT_SECRET);

    // Generate JWT token if credentials are valid
    const token = jwt.sign({ id: user.id, email: user.email, role: user.role }, "temporary_secret_key", { expiresIn: "1d" });

    console.log("User authenticated successfully:", email); // Log successful login

    res.json({
      token,
      user: {
        id: user.id,
        email: user.email,
        role_id: user.role_id,
        role_description: user.role_description,
        location_id: user.location_id,
        location_description: user.location_description,
      },
    });
  } catch (err) {
    console.error("Error during login:", err.message); // Log any unexpected errors
    res.status(500).json({ message: "Server error", error: err.message });
  }
};

const registerUser = async (req, res) => {
  const { email, username, password, roleId, locationId } = req.body;

  try {
    // const existingUser = await findUserByEmail(email);
    // if (existingUser) {
    //   return res.status(400).json({ message: "User already exists" });
    // }

    const findUserByEmail = async (email) => {
      console.log("Checking for existing user with email:", email);
      const [rows] = await db.query("SELECT * FROM users WHERE email = ?", [email]);
      return rows[0]; // agar user mila to row, warna undefined
    };

    const hashedPassword = await bcrypt.hash(password, 10);

    const newUser = await createUser(email, username, hashedPassword, roleId, locationId);

    const token = jwt.sign({ id: newUser.id, email: newUser.email, role_id: newUser.role_id }, process.env.JWT_SECRET || "temporary_secret_key", {
      expiresIn: "1d",
    });

    res.status(201).json({
      token,
      user: {
        id: newUser.id,
        email: newUser.email,
        username: newUser.username,
        role_id: newUser.role_id,
        role_description: newUser.role_description,
        location_id: newUser.location_id,
        location_description: newUser.location_description,
      },
    });
  } catch (err) {
    res.status(500).json({ message: "Server error", error: err.message });
  }
};

const getUsers = async (req, res) => {
  try {
    const users = await getAllUsers();
    res.json(users);
  } catch (err) {
    console.error("Error fetching users:", err.message);
    res.status(500).json({ message: "Server error", error: err.message });
  }
};

const getUser = async (req, res) => {
  const { id } = req.params;

  try {
    const user = await getUserById(id);
    if (!user) {
      return res.status(404).json({ message: "User not found" });
    }
    res.json(user);
  } catch (err) {
    console.error("Error fetching user:", err.message);
    res.status(500).json({ message: "Server error", error: err.message });
  }
};

const editUser = async (req, res) => {
  const { id } = req.params;
  const { email, username, password, roleId, locationId } = req.body;

  try {
    let updatedFields = {
      email,
      username,
      role_id: roleId,
      location_id: locationId,
    };

    if (password) {
      updatedFields.password = await bcrypt.hash(password, 10);
    }

    const updatedUser = await updateUser(id, updatedFields);

    if (!updatedUser) {
      return res.status(404).json({ message: "User not found" });
    }

    res.json({ message: "User updated successfully", user: updatedUser });
  } catch (err) {
    res.status(500).json({ message: "Server error", error: err.message });
  }
};

const deleteUserById = async (req, res) => {
  const { id } = req.params;

  try {
    const deleted = await deleteUser(id);

    if (!deleted) {
      return res.status(404).json({ message: "User not found" });
    }

    res.json({ message: "User deleted successfully" });
  } catch (err) {
    console.error("Error deleting user:", err.message);
    res.status(500).json({ message: "Server error", error: err.message });
  }
};

module.exports = {
  loginUser,
  registerUser,
  getUsers,
  getUser,
  editUser,
  deleteUserById,
};
