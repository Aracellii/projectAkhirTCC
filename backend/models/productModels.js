const Product = require("../schema/Product");

const findAll = async () => {
  return await Product.findAll({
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
    where: { product_id: id },
  });
};

const deleteById = async (id) => {
  return await Product.destroy({
    where: { product_id: id },
  });
};

module.exports = {
  findAll,
  create,
  findById,
  updateById,
  deleteById,
};