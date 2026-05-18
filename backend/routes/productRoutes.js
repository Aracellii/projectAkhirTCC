const express = require("express");
const router = express.Router();
const productController = require("../controllers/productController");
const { verifyAdmin } = require("../middleware/authMiddleware");

router.get("/products", verifyAdmin, productController.getAllProducts);
router.post("/products", verifyAdmin, productController.createProduct);
router.put("/products/:id", verifyAdmin, productController.updateProduct);
router.delete("/products/:id", verifyAdmin, productController.deleteProduct);

router.get("/categories", verifyAdmin, productController.getAllCategories);
router.get("/categories/:id", verifyAdmin, productController.getCategoryById);
router.post("/categories", verifyAdmin, productController.createCategory);
router.put("/categories/:id", verifyAdmin, productController.updateCategory);
router.delete("/categories/:id", verifyAdmin, productController.deleteCategory);

module.exports = router; 