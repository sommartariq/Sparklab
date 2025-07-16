const express = require("express");
const {
  loginUser,
  registerUser,
  getUsers,
  getUser,
  editUser,
  deleteUserById,
} = require("../controllers/authController"); // Import registerUser function

const router = express.Router();

router.post("/login", loginUser);
router.post("/register", registerUser);
router.get("/get/users", getUsers);
router.get("/get/users/:id", getUser);
router.put("/edit/users/:id", editUser);
router.delete("/delete/users/:id", deleteUserById);

module.exports = router;
