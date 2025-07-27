const multer = require("multer");
const path = require("path");
const fs = require("fs");

// Create folders if they don't exist
const createFolders = () => {
  const folders = [
    "uploads/vehiclephoto",
    "uploads/weightslip",
    "uploads/invoicepdf",
    "uploads/chequeimage",
    "uploads/chequepdf",
  ];

  folders.forEach((folder) => {
    if (!fs.existsSync(folder)) {
      fs.mkdirSync(folder, { recursive: true });
    }
  });
};
createFolders();

const storage = multer.diskStorage({
  destination: function (req, file, cb) {
    let folder = "uploads/";

    if (file.fieldname === "vehiclephoto") {
      folder += "vehiclephoto";
    } else if (file.fieldname === "weightslip") {
      folder += "weightslip";
    } else if (file.fieldname === "invoicepdf") {
      folder += "invoicepdf";
    } else if (file.fieldname === "chequeimage") {
      folder += "chequeimage";
    } else if (file.fieldname === "chequepdf") {
      folder += "chequepdf";
    }

    fs.mkdirSync(folder, { recursive: true });
    cb(null, folder);
  },

  filename: function (req, file, cb) {
    const uniqueName = Date.now() + "-" + Math.round(Math.random() * 1e9);
    const ext = path.extname(file.originalname);
    cb(null, uniqueName + ext);
  },
});

const upload = multer({ storage });

module.exports = upload;
