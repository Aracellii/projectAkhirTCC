const Category = require("../schema/Category");
const Product = require("../schema/Product");

const getAllCategories = async (req, res) => {
  try {
    const categories = await Category.findAll();
    res.status(200).json(categories);
  } catch (error) {
    res.status(500).json({ message: "Gagal memuat kategori" });
  }
};

const getCategoryStats = async (req, res) => {
  try {
    const categories = await Category.findAll();
    const products = await Product.findAll();

    const stats = categories.map((cat) => {
      const total_kg = products
        .filter((p) => p.category_id === cat.category_id)
        .reduce((sum, p) => sum + p.weight_kg, 0);

      return {
        category_id: cat.category_id,
        category_name: cat.category_name,
        credit_per_kg: cat.credit_per_kg,
        total_kg: total_kg,
      };
    });

    res.status(200).json(stats);
  } catch (error) {
    res.status(500).json({ message: "Gagal memuat statistik kategori", error: error.message });
  }
};

const createCategory = async (req, res) => {
  const { category_name, name, credit_per_kg } = req.body;
  const resolvedName = category_name || name;

  if (!resolvedName) {
    return res.status(400).json({ message: "Nama kategori harus diisi" });
  }

  try {
    const newCategory = await Category.create({
      category_name: resolvedName,
      credit_per_kg: credit_per_kg || 0,
    });
    res.status(201).json(newCategory);
  } catch (error) {
    res.status(400).json({
      message: "Gagal menyimpan kategori",
      error: error.message,
    });
  }
};

const updateCategory = async (req, res) => {
  const { id } = req.params;
  const { category_name, name, credit_per_kg } = req.body;
  const resolvedName = category_name || name;

  try {
    const category = await Category.findByPk(id);
    if (!category) {
      return res.status(404).json({ message: "Kategori tidak ditemukan" });
    }

    await category.update({
      category_name: resolvedName || category.category_name,
      credit_per_kg:
        credit_per_kg !== undefined ? credit_per_kg : category.credit_per_kg,
    });

    res.status(200).json(category);
  } catch (error) {
    res.status(500).json({
      message: "Gagal update kategori",
      error: error.message,
    });
  }
};

const getCategoryById = async (req, res) => {
  const { id } = req.params;

  try {
    const category = await Category.findByPk(id);
    if (!category) {
      return res.status(404).json({ message: "Kategori tidak ditemukan" });
    }

    res.status(200).json(category);
  } catch (error) {
    res.status(500).json({
      message: "Gagal memuat kategori",
      error: error.message,
    });
  }
};

const deleteCategory = async (req, res) => {
  const { id } = req.params;

  try {
    const category = await Category.findByPk(id);
    if (!category) {
      return res.status(404).json({ message: "Kategori tidak ditemukan" });
    }

    await category.destroy();
    res.status(200).json({ message: "Kategori berhasil dihapus" });
  } catch (error) {
    res.status(500).json({
      message: "Gagal menghapus kategori",
      error: error.message,
    });
  }
};

module.exports = {
  getAllCategories,
  getCategoryById,
  createCategory,
  updateCategory,
  deleteCategory,
  getCategoryStats,
};
