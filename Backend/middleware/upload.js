// Updated code to use 'public/storage' directory structure
const multer = require("multer");
const path = require("path");
const fs = require("fs");

// Create folders if they don't exist
const createFolders = () => {
  const folders = [
    "public/storage/invoices/images",
    "public/storage/invoices/pdfs",
    "public/storage/cheque/images",
    "public/storage/cheque/pdfs",
    "public/storage/weightslip",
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
    let folder = "public/storage/";

    if (file.fieldname === "invoiceimage") {
      folder += "invoices/images";
    } else if (file.fieldname === "invoicepdf") {
      folder += "invoices/pdfs";
    } else if (file.fieldname === "chequeimage") {
      folder += "cheque/images";
    } else if (file.fieldname === "chequepdf") {
      folder += "cheque/pdfs";
    } else if (file.fieldname === "weightslip") {
      folder += "weightslip";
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
