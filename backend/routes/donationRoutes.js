const express = require("express");
const router = express.Router();
const donationController = require("../controllers/donationController");
const { verifyToken } = require("../middleware/authMiddleware");

router.get("/donations", verifyToken, donationController.getMyDonations);
router.get("/donations/products/user/:id",verifyToken,donationController.getProductsByUserId);
router.get("/donations/products/user/:id",verifyToken,donationController.getAllProduts);
router.get("/donations/recent", verifyToken, donationController.getRecentDonations);
router.post("/donations", verifyToken, donationController.createDonation);

module.exports = router;
