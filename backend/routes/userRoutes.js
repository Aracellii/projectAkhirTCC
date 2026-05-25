const express = require("express");
const router = express.Router();
const userController = require("../controllers/userController");
const { verifyToken } = require("../middleware/authMiddleware"); 

router.get("/", userController.getAllUsers);
router.get("/summary", verifyToken, userController.getUserDashboardSummary);
router.get("/:id", userController.getUserById);
router.post("/", userController.createUser);
router.post("/login", userController.login);
router.put("/:id", userController.updateUser);
router.delete("/:id", userController.deleteUser);

module.exports = router;