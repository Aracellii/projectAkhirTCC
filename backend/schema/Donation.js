const { DataTypes } = require("sequelize");
const sequelize = require("../config/database");

const Donation = sequelize.define(
  "Donation",
  {
    donation_id: {
      type: DataTypes.INTEGER,
      primaryKey: true,
      autoIncrement: true,
    },
    user_id: {
      type: DataTypes.INTEGER,
      allowNull: false,
    },
    machine_id: {
      type: DataTypes.INTEGER,
      allowNull: false,
    },
    total_credit: {
      type: DataTypes.INTEGER,
      allowNull: false,
      defaultValue: 0,
    },
  },
  {
    tableName: "Donations",
    timestamps: true,
  }
);

module.exports = Donation;
