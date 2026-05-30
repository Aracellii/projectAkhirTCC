const express = require("express");
const router = express.Router();
const categoryController = require("../controllers/categoryController");
const { verifyAdmin, verifyToken } = require("../middleware/authMiddleware");

router.get("/categories", verifyToken, categoryController.getAllCategories);
router.get("/categories/stats", verifyAdmin, categoryController.getCategoryStats);
router.get("/categories/:id", verifyToken, categoryController.getCategoryById);
router.post("/categories", verifyAdmin, categoryController.createCategory);
router.put("/categories/:id", verifyAdmin, categoryController.updateCategory);
router.delete("/categories/:id", verifyAdmin, categoryController.deleteCategory);

module.exports = router;
