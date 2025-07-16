const express = require("express");
const {
  createvendor,
  getallvendor,
  getvendorbyid,
  updatevendor,
  deletevendor,
} = require("../controllers/vendercontroller");

const router = express.Router();

router.post("/create", createvendor);
router.get("/get", getallvendor);
router.get("/get/:id", getvendorbyid);
router.put("/edit/:id", updatevendor);
router.delete("/delete/:id", deletevendor);

module.exports = router;
