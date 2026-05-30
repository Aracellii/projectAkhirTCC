const { Op } = require("sequelize");
const sequelize = require("../config/database");
const Donation = require("../schema/Donation");
const Product = require("../schema/Product");
const Category = require("../schema/Category");
const Machine = require("../schema/Machine");
const User = require("../schema/User");
const ScanLog = require("../schema/ScanLog");
const donationModel = require("../models/donationModels");
const { get } = require("../routes/donationRoutes");

const getMyDonations = async (req, res) => {
  try {
    const userId = req.user.user_id;
    const donations = await donationModel.findAllByUser(userId, {
      include: [{ model: Product, as: "products" }],
    });
    res.status(200).json(donations);
  } catch (error) {
    res.status(500).json({ message: "Gagal memuat data donasi" });
  }
};

const getProductsByUserId = async (req, res) => {
  const rawUserId = Number(req.params.id);
  if (!Number.isInteger(rawUserId)) {
    return res.status(400).json({ message: "User ID tidak valid" });
  }

  if (req.user.roles !== "admin" && req.user.user_id !== rawUserId) {
    return res.status(403).json({ message: "Akses ditolak" });
  }

  try {
    const products = await Product.findAll({
      include: [
        {
          model: Donation,
          as: "donation",
          where: { user_id: rawUserId },
          attributes: [
            "donation_id",
            "user_id",
            "machine_id",
            "total_credit",
            "createdAt",
            "updatedAt",
          ],
        },
      ],
      order: [["createdAt", "DESC"]],
    });

    return res.status(200).json(products);
  } catch (error) {
    return res.status(500).json({
      message: "Gagal memuat produk pengguna",
      error: error.message,
    });
  }
};

const getAllProducts = async (req, res) => {
  try {
    const products = await Product.findAll({
      include: [
        {
          model: Donation,
          as: "donation",
          attributes: [
            "donation_id",
            "user_id",
            "machine_id",
            "total_credit",
            "createdAt",
            "updatedAt",
          ],
        },
      ],
      order: [["createdAt", "DESC"]],
    });

    return res.status(200).json(products);
  } catch (error) {
    return res.status(500).json({
      message: "Gagal memuat produk pengguna",
      error: error.message,
    });
  }
}
  
const createDonation = async (req, res) => {
  const userId = req.user.user_id;
  const { machine_id, products } = req.body;

  if (!machine_id || !Array.isArray(products) || products.length === 0) {
    return res.status(400).json({
      message: "machine_id dan products wajib diisi",
    });
  }

  const invalidProduct = products.find(
    (item) => !item.category_id || !item.weight_kg || item.weight_kg <= 0
  );
  if (invalidProduct) {
    return res.status(400).json({
      message: "Setiap produk harus memiliki category_id dan weight_kg > 0",
    });
  }

  try {
    const machine = await Machine.findByPk(machine_id);
    if (!machine) {
      return res.status(404).json({ message: "Mesin tidak ditemukan" });
    }
    if (!machine.is_active) {
      return res.status(400).json({ message: "Mesin tidak aktif" });
    }

    const categoryIds = [...new Set(products.map((p) => p.category_id))];
    const categories = await Category.findAll({
      where: { category_id: { [Op.in]: categoryIds } },
    });

    if (categories.length !== categoryIds.length) {
      return res.status(400).json({ message: "Kategori tidak valid" });
    }

    const categoryCreditMap = new Map(
      categories.map((cat) => [cat.category_id, cat.credit_per_kg])
    );

    const totalCredit = products.reduce((sum, item) => {
      const credit = categoryCreditMap.get(item.category_id) || 0;
      return sum + credit * item.weight_kg;
    }, 0);

    const result = await sequelize.transaction(async (transaction) => {
      await User.increment(
        { credit: totalCredit },
        { where: { user_id: userId }, transaction }
      );

      const donation = await donationModel.create(
        {
          user_id: userId,
          machine_id,
          total_credit: totalCredit,
        },
        { transaction }
      );

      const productPayload = products.map((item) => ({
        donation_id: donation.donation_id,
        category_id: item.category_id,
        weight_kg: item.weight_kg,
      }));

      await Product.bulkCreate(productPayload, { transaction });

      const fullDonation = await Donation.findByPk(donation.donation_id, {
        include: [{ model: Product, as: "products" }],
        transaction,
      });

      return fullDonation;
    });

    try {
      await ScanLog.create({
        user_id: userId,
        machine_id,
        donation_id: result.donation_id,
      });
    } catch (logError) {
      console.error("Failed to write scan log:", logError.message);
    }

    res.status(201).json(result);
  } catch (error) {
    res.status(500).json({
      message: "Gagal membuat donasi",
      error: error.message,
    });
  }
};

const getRecentDonations = async (req, res) => {
  const userId = req.user ? req.user.user_id : null;

  try {
    const recentDonations = await donationModel.findAllByUser(userId, {
      limit: 2 
    });

    res.status(200).json({
      message: "Recent donations retrieved successfully",
      data: recentDonations,
    });
  } catch (error) {
    res.status(500).json({
      message: "Error retrieving recent donations",
      error: error.message,
    });
  }
};

module.exports = {
  getMyDonations,
  createDonation,
  getProductsByUserId,
  getRecentDonations,
  getAllProducts,
};
