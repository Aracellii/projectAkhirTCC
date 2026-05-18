const { DataTypes } = require('sequelize');
const db = require('../config/database');

const Category = db.define('Category', {
  name: { type: DataTypes.STRING, allowNull: false },
  credit_per_kg: { type: DataTypes.INTEGER, defaultValue: 0 }
}, { timestamps: false });

module.exports = Category;