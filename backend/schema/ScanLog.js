const { DataTypes } = require("sequelize");
const logSequelize = require("../config/logDatabase");

const ScanLog = logSequelize.define(
  "ScanLog",
  {
    scan_log_id: {
      type: DataTypes.INTEGER,
      primaryKey: true,
      autoIncrement: true,
    },
    scanned_at: {
      type: DataTypes.DATE,
      allowNull: false,
      defaultValue: DataTypes.NOW,
    },
    user_id: {
      type: DataTypes.INTEGER,
      allowNull: true,
    },
    machine_id: {
      type: DataTypes.INTEGER,
      allowNull: false,
    },
    donation_id: {
      type: DataTypes.INTEGER,
      allowNull: true,
    },
  },
  {
    tableName: "scan_logs",
    timestamps: false,
  }
);

module.exports = ScanLog;
