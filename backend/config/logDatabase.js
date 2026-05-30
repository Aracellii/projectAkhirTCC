const { Sequelize } = require("sequelize");
require("dotenv").config();

const logSequelize = new Sequelize(
  process.env.LOG_DB_NAME,
  process.env.LOG_DB_USER,
  process.env.LOG_DB_PASS,
  {
    dialect: "postgres",
    host: process.env.LOG_DB_HOST,
    port: Number(process.env.LOG_DB_PORT) || 5432,
    logging: false,
  }
);

module.exports = logSequelize;
