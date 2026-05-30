const express = require("express");
const router = express.Router();
const logController = require("../controllers/logController");
const { verifyAdmin } = require("../middleware/authMiddleware");

// Gunakan verifyAdmin karena biasanya log hanya untuk admin
router.get("/logs", verifyAdmin, logController.getAllLogs);

module.exports = router;
