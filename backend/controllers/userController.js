const userModel = require("../models/userModels");
const donationModel = require("../models/donationModels");
const Product = require("../schema/Product");
const bcrypt = require("bcrypt");
const jwt = require("jsonwebtoken");
require("dotenv").config();

const getAllUsers = async (req, res) => {
  try {
    const allDataUser = await userModel.findAll();
    res.status(200).json({
      message: "Users retrieved successfully",
      data: allDataUser,
    });
  } catch (error) {
    res.status(500).json({
      message: "Error retrieving users",
      error: error.message,
    });
  }
};

const createUser = async (req, res) => {
  const { username, email, password, roles } = req.body;
  const normalizedRole = typeof roles === "string" ? roles.toLowerCase() : "user";
  const allowedRoles = ["admin", "user"];

  const existingUser = await userModel.findByUsername(username);
  if (existingUser) {
    return res.status(400).json({ message: "Username already exists" });
  }


  if (!password) {
    return res.status(400).json({ message: "Password is required" });
  }

  if (!allowedRoles.includes(normalizedRole)) {
    return res.status(400).json({ message: "roles must be 'admin' or 'user'" });
  }

  try {
    const hashed = await bcrypt.hash(password, 10);
    const newUser = await userModel.create({ username, email, password: hashed, roles: normalizedRole });
    res.status(201).json({
      message: "User created successfully",
      data: {
        user_id: newUser.user_id,
        username: newUser.username,
        email: newUser.email,
        roles: newUser.roles,
        credit: newUser.credit,
      },
    });
  } catch (error) {
    res.status(400).json({
      message: "Validation error",
      error: error.message,
    });
  }
};

const login = async (req, res) => {
  const { username, password } = req.body;
  if (!username || !password) {
    return res.status(400).json({ message: "username and password required" });
  }

  try {
    const user = await userModel.findByUsername(username);
    if (!user) return res.status(401).json({ message: "Invalid credentials" });

    const match = await bcrypt.compare(password, user.password);
    if (!match) return res.status(401).json({ message: "Invalid credentials" });

    const token = jwt.sign(
      { user_id: user.user_id, username: user.username, roles: user.roles },
      process.env.JWT_SECRET || "secret",
      { expiresIn: "1d" }
    );
    res.status(200).json({ message: "Login successful", token, roles: user.roles });
  } catch (error) {
    res.status(500).json({ message: "Login error", error: error.message });
  }
};

const getUserById = async (req, res) => {
  const { id } = req.params;

  try {
    const user = await userModel.findById(id);

    if (!user) {
      return res.status(404).json({
        message: "User not found",
      });
    }

    res.status(200).json({
      message: "User retrieved successfully",
      data: user,
    });

  } catch (error) {
    res.status(500).json({
      message: "Error retrieving user",
      error: error.message,
    });
  }
};

const updateUser = async (req, res) => {
  const { id } = req.params;
  const { username, email } = req.body;

  try {

    const user = await userModel.findById(id);

    if (!user) {
      return res.status(404).json({
        message: "User not found",
      });
    }

    const updatedUser = await userModel.updateById(id, { username, email });
    res.status(200).json({
      message: "User updated successfully",
      data: updatedUser,
    });
  } catch (error) {
    res.status(500).json({
      message: "Error updating user",
      error: error.message,
    });
  }
};

const deleteUser = async (req, res) => {
  const { id } = req.params;

  try {

    const user = await userModel.findById(id);
    if (!user) {
      return res.status(404).json({
        message: "User not found",
      });
    }

    const deletedUser = await userModel.deleteById(id);
    res.status(200).json({
      message: "User deleted successfully",
      data: deletedUser,
    });
  } catch (error) {
    res.status(500).json({
      message: "Error deleting user",
      error: error.message,
    });
  }
};

const getUserDashboardSummary = async (req, res) => {
  const userId = req.user ? req.user.user_id : null;

  try {

    const user = await userModel.findById(userId);
    if (!user) {
      return res.status(404).json({ message: "User tidak ditemukan" });
    }
    let finalWeight = 0.0;
    try {

      const donations = await donationModel.findAllByUser(userId);
      if (donations && donations.length > 0) {
        const donationIds = donations.map(d => d.donation_id);

        const totalWeight = await Product.sum('weight_kg', {
          where: {
            donation_id: donationIds
          }
        });

        finalWeight = totalWeight || 0.0;
      }
    } catch (err) {
      console.error("Gagal menghitung total berat produk:", err.message);
      finalWeight = 0.0; 
    }

    res.status(200).json({
      message: "Dashboard summary retrieved successfully",
      data: {
        username: user.username,
        email: user.email,
        total_balance: parseInt(user.credit) || 0, 
        total_weight: Number(finalWeight),
      }
    });

  } catch (error) {
    res.status(500).json({
      message: "Error retrieving dashboard summary",
      error: error.message,
    });
  }
};

module.exports = {
  getAllUsers,
  createUser,
  login,
  getUserById,
  updateUser,
  deleteUser,
  getUserDashboardSummary,
};
