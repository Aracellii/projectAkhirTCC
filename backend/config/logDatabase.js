const { Sequelize } = require("sequelize");
require("dotenv").config();

const logSequelize = new Sequelize(
  process.env.LOG_DB_NAME,
  process.env.LOG_DB_USER,
  process.env.LOG_DB_PASS,
  {
    dialect: "postgres",
    host: `/cloudsql/${process.env.LOG_INSTANCE_CONNECTION_NAME}`,
    logging: false,
  }
);

module.exports = logSequelize;