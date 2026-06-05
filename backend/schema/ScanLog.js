// const { DataTypes } = require("sequelize");
// const logSequelize = require("../config/logDatabase");

// Mocked ScanLog to disable PostgreSQL
const ScanLog = {
  create: async (data) => {
    console.log("Mocked ScanLog.create called with:", data);
    return data;
  },
  findAll: async () => {
    console.log("Mocked ScanLog.findAll called");
    return [];
  }
};

module.exports = ScanLog;
