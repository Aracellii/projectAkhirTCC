const Product = require("../schema/Product");

const findAll = async (user_id) => {
  const whereClause = user_id ? { user_id } : {};
  return await Product.findAll({
    where: whereClause,
    order: [["createdAt", "DESC"]],
  });
};

const create = async (productData) => {
  return await Product.create(productData);
};

const findById = async (id) => {
  return await Product.findByPk(id);
};

const updateById = async (id, productData) => {
  return await Product.update(productData, {
    where: { id: id },
  });
};

const deleteById = async (id) => {
  return await Product.destroy({
    where: { id: id },
  });
};

module.exports = {
  findAll,
  create,
  findById,
  updateById,
  deleteById,
};