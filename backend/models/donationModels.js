const Donation = require("../schema/Donation");

const create = async (donationData, options = {}) => {
  return await Donation.create(donationData, options);
};

const findAllByUser = async (userId, options = {}) => {
  return await Donation.findAll({
    where: { user_id: userId },
    order: [["createdAt", "DESC"]],
    ...options,
  });
};

const findById = async (id, options = {}) => {
  return await Donation.findByPk(id, options);
};

module.exports = {
  create,
  findAllByUser,
  findById,
};
