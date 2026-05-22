const machineModel = require("../models/machineModels");

const getAllMachines = async (req, res) => {
  try {
    const machines = await machineModel.findAll();
    res.status(200).json(machines);
  } catch (error) {
    res.status(500).json({ message: "Gagal memuat data mesin" });
  }
};

const createMachine = async (req, res) => {
  const { name, address, city, latitude, longitude, is_active } = req.body;

  if (!name || !address || !city) {
    return res
      .status(400)
      .json({ message: "Nama, alamat, dan kota harus diisi" });
  }

  try {
    const newMachine = await machineModel.create({
      name,
      address,
      city,
      latitude: latitude || null,
      longitude: longitude || null,
      is_active: is_active !== undefined ? is_active : true,
    });
    res.status(201).json(newMachine);
  } catch (error) {
    res.status(400).json({
      message: "Gagal menyimpan data mesin",
      error: error.message,
    });
  }
};

const updateMachine = async (req, res) => {
  const { id } = req.params;
  const { name, address, city, latitude, longitude, is_active } = req.body;

  try {
    const machine = await machineModel.findById(id);
    if (!machine) {
      return res.status(404).json({ message: "Mesin tidak ditemukan" });
    }

    await machineModel.updateById(id, {
      name: name || machine.name,
      address: address || machine.address,
      city: city || machine.city,
      latitude: latitude !== undefined ? latitude : machine.latitude,
      longitude: longitude !== undefined ? longitude : machine.longitude,
      is_active: is_active !== undefined ? is_active : machine.is_active,
    });

    const updatedMachine = await machineModel.findById(id);
    res.status(200).json(updatedMachine);
  } catch (error) {
    res.status(500).json({
      message: "Gagal update data mesin",
      error: error.message,
    });
  }
};

const deleteMachine = async (req, res) => {
  const { id } = req.params;

  try {
    const machine = await machineModel.findById(id);
    if (!machine) {
      return res.status(404).json({ message: "Mesin tidak ditemukan" });
    }

    await machineModel.deleteById(id);
    res.status(200).json({ message: "Mesin berhasil dihapus" });
  } catch (error) {
    res.status(500).json({
      message: "Gagal menghapus data mesin",
      error: error.message,
    });
  }
};

module.exports = {
  getAllMachines,
  createMachine,
  updateMachine,
  deleteMachine,
};
