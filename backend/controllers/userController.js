const userModel = require("../models/userModels");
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
  // id diambil dari token JWT yang sudah di-decode oleh middleware auth Anda
  const userId = req.user.user_id;

  try {
    // 1. Ambil data user saat ini untuk mendapatkan saldo/credit ter-update
    const user = await userModel.findById(userId);
    if (!user) {
      return res.status(404).json({ message: "User tidak ditemukan" });
    }

    // 2. Hitung total berat sampah yang pernah disetor oleh user ini.
    // Catatan: Jika model Anda memiliki fungsi agregasi langsung seperti `donationModel.sumWeightByUserId(userId)`, 
    // itu jauh lebih baik. Jika belum, kita bisa menarik data donasi user ini di level database.
    // Di sini kita asumsikan query agregasi sederhana atau default ke 0 jika user baru.
    const totalWeight = user.total_weight_kg || 0;

    res.status(200).json({
      message: "Dashboard summary retrieved successfully",
      data: {
        username: user.username,
        email: user.email,
        total_balance: user.credit || 0, // Mengambil field credit Anda sebagai saldo
        total_weight: totalWeight,      // Total akumulasi berat sampah
      },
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
