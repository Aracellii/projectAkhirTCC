const User = require("../schema/User");

const findAll = async () => {
  return await User.findAll({
    attributes: ["user_id", "username", "email", "roles", "credit"],
  });
};

const create = async (userData) => {
  return await User.create(userData);
}

const findById = async (id) => {
  return await User.findByPk(id, {
    attributes: ["user_id", "username", "email", "roles", "credit"],
  });
}

const findByUsername = async (username) => {
  return await User.findOne({ where: { username } });
}

const updateById = async (id, userData) => {
  return await User.update(userData, {
    where: {
      user_id: id,
    },
  });
}

const deleteById = async (id) => {
  return await User.destroy({
    where: {
      user_id: id,
    },
  });
}

module.exports = {
  findAll,
  create,
  findById,
  findByUsername,
  updateById,
  deleteById,
};
