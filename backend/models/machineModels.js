const Machine = require("../schema/Machine");

const findAll = async () => {
  return await Machine.findAll();
};

const create = async (machineData) => {
  return await Machine.create(machineData);
};

const findById = async (id) => {
  return await Machine.findByPk(id);
};

const updateById = async (id, machineData) => {
  return await Machine.update(machineData, {
    where: { machine_id: id },
  });
};

const deleteById = async (id) => {
  return await Machine.destroy({
    where: { machine_id: id },
  });
};


module.exports = {
  findAll,
  create,
  findById,
  updateById,
  deleteById,
};
