const { Sequelize } = require("sequelize");
require("dotenv").config();

const logSequelize = new Sequelize(
  process.env.LOG_DB_NAME || "tcc_log_db",
  process.env.LOG_DB_USER || "postgres",
  process.env.LOG_DB_PASS || "postgres",
  {
    dialect: "postgres",
    host: process.env.LOG_DB_HOST || "127.0.0.1",
    port: process.env.LOG_DB_PORT || 5432,
    logging: false,
  }
);

module.exports = logSequelize;