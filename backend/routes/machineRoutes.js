const express = require("express");
const router = express.Router();
const machineController = require("../controllers/machineController");
const { verifyAdmin } = require("../middleware/authMiddleware");

router.get("/machines", machineController.getAllMachines);
router.post("/machines", verifyAdmin, machineController.createMachine);
router.put("/machines/:id", verifyAdmin, machineController.updateMachine);
router.delete("/machines/:id", verifyAdmin, machineController.deleteMachine);
router.get("/machines/:id/qr", machineController.getQrMachine);

module.exports = router;