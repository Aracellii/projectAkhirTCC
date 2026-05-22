// Import Package dan File
const express = require("express");
const sequelize = require("./config/database");
const userRoutes = require("./routes/userRoutes");
const productRoutes = require("./routes/productRoutes"); // Tambahkan ini
const donationRoutes = require("./routes/donationRoutes");
const machineRoutes = require("./routes/machineRoutes");
const categoryRoutes = require("./routes/categoryRoutes");

// Inisialisasi Express dan Cors
const app = express();
const cors = require("cors");

app.use(cors()); 

// Middleware untuk parsing JSON
app.use(express.json());

app.get("/", (req, res) => {
  res.send("API Waste Management is Running...");
});

// Setting Schema (Agar Sequelize generate tabel)
require("./schema/User");
require("./schema/Category");
require("./schema/Product");
require("./schema/Machine");
require("./schema/Donation");

const Donation = require("./schema/Donation");
const Product = require("./schema/Product");

Donation.hasMany(Product, { foreignKey: "donation_id", as: "products" });
Product.belongsTo(Donation, { foreignKey: "donation_id", as: "donation" });

// Setting Routes
app.use("/api/v1/users", userRoutes);
app.use("/api/v1", productRoutes);
app.use("/api/v1", machineRoutes);
app.use("/api/v1", donationRoutes);
app.use("/api/v1", categoryRoutes);

// Sync Database dan Jalankan Server
const port = process.env.PORT || 5000;

const startServer = async () => {
  await sequelize.sync({ alter: true });
  console.log("Database synced");
  app.listen(port, () => console.log(`Server running on port ${port}`));
};

startServer();