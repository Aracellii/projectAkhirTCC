// Import Package dan File
const express = require("express");
const sequelize = require("./config/database");
// const logSequelize = require("./config/logDatabase");
const userRoutes = require("./routes/userRoutes");
const donationRoutes = require("./routes/donationRoutes");
const machineRoutes = require("./routes/machineRoutes");
const categoryRoutes = require("./routes/categoryRoutes");
const logRoutes = require("./routes/logRoutes");

// Inisialisasi Express dan Cors
const app = express();
const cors = require("cors");

app.use(cors()); 

app.use(express.json());

app.get("/", (req, res) => {
  res.send("API Waste Management is Running...");
});

require("./schema/User");
require("./schema/Category");
require("./schema/Product");
require("./schema/Machine");
require("./schema/Donation");
require("./schema/ScanLog");

const Donation = require("./schema/Donation");
const Product = require("./schema/Product");

Donation.hasMany(Product, { foreignKey: "donation_id", as: "products" });
Product.belongsTo(Donation, { foreignKey: "donation_id", as: "donation" });

// Setting Routes
app.use("/api/v1/users", userRoutes);
app.use("/api/v1", machineRoutes);
app.use("/api/v1", donationRoutes);
app.use("/api/v1", categoryRoutes);
app.use("/api/v1", logRoutes);

const PORT = process.env.PORT || 8080;

const startServer = async () => {
  try {
    await sequelize.sync();
    console.log("Database synced");

    app.listen(PORT, () => {
      console.log(`Server running on port ${PORT}`);
    });

    // logSequelize
    //   .sync()
    //   .then(() => {
    //     console.log("Log database synced");
    //   })
    //   .catch((error) => {
    //     console.error("Log database sync failed:", error);
    //   });
  } catch (error) {
    console.error("Failed to start server:", error);
  }
};

startServer();