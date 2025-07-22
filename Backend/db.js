require("dotenv").config();
const mysql = require("mysql2");

// const con = mysql.createConnection({
//   host: process.env.DB_HOST || "mse.cmhtow9ilbx4.eu-north-1.rds.amazonaws.com",
//   user: process.env.DB_USER || "admin",
//   password: process.env.DB_PASSWORD || "Sparklab-123",
//   database: process.env.DB_NAME || "mse",
//   port: process.env.DB_PORT || 3306,
// });

const con = mysql.createConnection({
  host: "localhost",
  user: "root",
  password: "",
  database: "sparklab_mse_02",
  port: 3306,
});

const promiseCon = con.promise();

con.connect((err) => {
  if (err) {
    console.error("Database connection failed:", err.message);
    process.exit(1);
  } else {
    console.log("Connected to MySQL Database successfully!");
  }
});

module.exports = promiseCon;
