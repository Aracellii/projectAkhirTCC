const QRCode = require("qrcode");
const { Storage } = require("@google-cloud/storage");
const machineModel = require("../models/machineModels");

const storage = new Storage();
const BUCKET_NAME = "projectakhir";

const buildMachinePayload = (input, fallback = {}) => ({
  name: input.name || fallback.name,
  address: input.address || fallback.address,
  city: input.city || fallback.city,
  latitude: input.latitude !== undefined ? input.latitude : fallback.latitude,
  longitude: input.longitude !== undefined ? input.longitude : fallback.longitude,
  is_active: input.is_active !== undefined ? input.is_active : fallback.is_active,
});

const buildQrPayload = (machine) => ({
  machine_id: machine.machine_id,
  machine_status: machine.is_active ? "active" : "inactive",
  is_active: !!machine.is_active,
});

const generateQrForMachine = async (machine) => {
  const qrFilename = `machine_${machine.machine_id}.png`;

  const qrBuffer = await QRCode.toBuffer(
    JSON.stringify(buildQrPayload(machine)),
    {
      type: "png",
      errorCorrectionLevel: "M",
    }
  );

  const file = storage
    .bucket(BUCKET_NAME)
    .file(`qr/${qrFilename}`);

  await file.save(qrBuffer, {
    contentType: "image/png",
  });

  await file.makePublic();

  return `https://storage.googleapis.com/${BUCKET_NAME}/qr/${qrFilename}`;
};

const getAllMachines = async (req, res) => {
  try {
    const machines = await machineModel.findAll();
    res.status(200).json(machines);
  } catch (error) {
    res.status(500).json({ message: "Gagal memuat data mesin" });
  }
};

const createMachine = async (req, res) => {
  const { name, address, city } = req.body;

  if (!name || !address || !city) {
    return res
      .status(400)
      .json({ message: "Nama, alamat, dan kota harus diisi" });
  }

  try {
    const newMachine = await machineModel.create({
      ...buildMachinePayload(req.body),
      latitude: req.body.latitude || null,
      longitude: req.body.longitude || null,
      is_active: req.body.is_active !== undefined ? req.body.is_active : true,
    });

    const qrFile = await generateQrForMachine(newMachine);

    res.status(201).json({
      machine: newMachine,
      qr_file: qrFile,
    });
  } catch (error) {
    res.status(400).json({
      message: "Gagal menyimpan data mesin",
      error: error.message,
    });
  }
};

const updateMachine = async (req, res) => {
  const { id } = req.params;
  try {
    const machine = await machineModel.findById(id);
    if (!machine) {
      return res.status(404).json({ message: "Mesin tidak ditemukan" });
    }

    const payload = buildMachinePayload(req.body, machine);
    await machineModel.updateById(id, payload);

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

const getQrMachine = async (req, res) => {
  const { id } = req.params;
  try {
    const file = storage.bucket(BUCKET_NAME).file(`qr/machine_${id}.png`);
    const [exists] = await file.exists();
    if (!exists) {
      return res.status(404).json({ message: "QR tidak ditemukan" });
    }
    res.setHeader("Content-Type", "image/png");
    file.createReadStream().pipe(res);
  } catch (error) {
    res.status(500).json({ message: "Gagal mengambil QR", error: error.message });
  }
};


module.exports = {
  getAllMachines,
  createMachine,
  updateMachine,
  deleteMachine,
  getQrMachine,
};