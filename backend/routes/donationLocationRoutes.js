const express = require("express");
const router = express.Router();
const donationLocationController = require("../controllers/donationLocationController");
const { verifyAdmin } = require("../middleware/authMiddleware");

router.get("/donation-locations", donationLocationController.getAllDonationLocations);
router.post("/donation-locations", verifyAdmin, donationLocationController.createDonationLocation);
router.put("/donation-locations/:id", verifyAdmin, donationLocationController.updateDonationLocation);
router.delete("/donation-locations/:id", verifyAdmin, donationLocationController.deleteDonationLocation);

module.exports = router;
