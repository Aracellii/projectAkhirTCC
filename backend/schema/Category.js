const { DataTypes } = require("sequelize");
const sequelize = require("../config/database");

const Category = sequelize.define("Category", {
  name: {
    type: DataTypes.STRING,
    allowNull: false,
  },
  credit_per_kg: {
    type: DataTypes.INTEGER,
    defaultValue: 0,
  },
}, { timestamps: false });

module.exports = Category;