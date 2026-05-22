const productModel = require("../models/productModels");
const Category = require("../schema/Category"); // Import langsung untuk kategori sederhana

// --- Kategori ---
const getAllCategories = async (req, res) => {
  try {
    const categories = await Category.findAll();
    res.status(200).json(categories);
  } catch (error) {
    res.status(500).json({ message: "Gagal memuat kategori" });
  }
};

const createCategory = async (req, res) => {
  const { category_name, name, credit_per_kg } = req.body;
  const resolvedName = category_name || name;

  // Validasi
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
      error: error.message 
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

const getAllProducts = async (req, res) => {
  try {
    const products = await productModel.findAll();
    res.status(200).json(products);
  } catch (error) {
    res.status(500).json({ message: "Error retrieving products", error: error.message });
  }
};

const createProduct = async (req, res) => {
  const { donation_id, category_id, weight_kg } = req.body;
  if (!category_id || weight_kg === undefined) {
    return res.status(400).json({ message: "category_id dan weight_kg wajib diisi" });
  }
  try {
    const newProduct = await productModel.create({
      donation_id: donation_id || null,
      category_id,
      weight_kg,
    });
    res.status(201).json(newProduct);
  } catch (error) {
    res.status(400).json({ message: "Gagal menyimpan produk" });
  }
};

const updateProduct = async (req, res) => {
  const { id } = req.params;
  try {
    const product = await productModel.findById(id);
    if (!product) return res.status(404).json({ message: "Produk tidak ditemukan" });

    await productModel.updateById(id, req.body);
    const updated = await productModel.findById(id);
    res.status(200).json(updated);
  } catch (error) {
    res.status(500).json({ message: "Gagal update produk" });
  }
};

const deleteProduct = async (req, res) => {
  const { id } = req.params;
  try {
    await productModel.deleteById(id);
    res.status(200).json({ message: "Produk berhasil dihapus" });
  } catch (error) {
    res.status(500).json({ message: "Gagal menghapus produk" });
  }
};

module.exports = {
  getAllCategories,
  getCategoryById,
  createCategory,
  updateCategory,
  deleteCategory,
  getAllProducts,
  createProduct,
  updateProduct,
  deleteProduct,
};