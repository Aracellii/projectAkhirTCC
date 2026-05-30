const ScanLog = require("../schema/ScanLog");

const getAllLogs = async (req, res) => {
  try {
    const logs = await ScanLog.findAll({
      order: [["scanned_at", "DESC"]],
    });
    res.status(200).json(logs);
  } catch (error) {
    res.status(500).json({ message: "Gagal memuat log", error: error.message });
  }
};

module.exports = { getAllLogs };
