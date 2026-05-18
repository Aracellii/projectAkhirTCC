// Import Package dan File
const express = require("express");
const sequelize = require("./config/database");
const userRoutes = require("./routes/userRoutes");
const productRoutes = require("./routes/productRoutes"); // Tambahkan ini
const donationLocationRoutes = require("./routes/donationLocationRoutes");
const Category = require("./schema/Category");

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
require("./schema/DonationLocation");  

// Setting Routes
app.use("/api/v1/users", userRoutes);
app.use("/api/v1", productRoutes);
app.use("/api/v1", donationLocationRoutes);

// Sync Database dan Jalankan Server
const port = process.env.PORT || 5000;

const startServer = async () => {
  await sequelize.sync({ alter: true });
  console.log("Database synced");
  app.listen(port, () => console.log(`Server running on port ${port}`));
};

startServer();