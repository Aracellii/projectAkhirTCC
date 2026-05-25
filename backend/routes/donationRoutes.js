const express = require("express");
const router = express.Router();
const donationController = require("../controllers/donationController");
const { verifyToken } = require("../middleware/authMiddleware");

router.get("/donations", verifyToken, donationController.getMyDonations);
router.get("/donations/users/:id/products",verifyToken,donationController.getProductsByUserId);
router.post("/donations", verifyToken, donationController.createDonation);

module.exports = router;
