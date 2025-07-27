const express = require("express");
const app = express();
const connectDB = require("./db");
const authRoutes = require("./routes/authRoutes");
const roleRoutes = require("./routes/roleRoutes");
const locationRoutes = require("./routes/locationRoute");
const vendorRoutes = require("./routes/vendorRoutes");
const fueltypeRoutes = require("./routes/fueltypeRoutes");
const supplylogRoutes = require("./routes/supplylog");
const supplyledgerRoutes = require("./routes/supplyledger");
const assignmentRoutes = require("./routes/assignmentRoute");
const paymentlogRoutes = require("./routes/paymentlogRoute");

// connectDB();

const cors = require("cors");

app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use("/api/auth", authRoutes);
app.use("/api/role", roleRoutes);
app.use("/api/location", locationRoutes);
app.use("/api/vendor", vendorRoutes);
app.use("/api/fueltype", fueltypeRoutes);
app.use("/api/supplylog", supplylogRoutes);
app.use("/api/supplierledger", supplyledgerRoutes);
app.use("/api/assignment", assignmentRoutes);
app.use("/api/paymentlog", paymentlogRoutes);

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});
