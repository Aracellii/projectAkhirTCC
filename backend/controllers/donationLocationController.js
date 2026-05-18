const DonationLocation = require("../schema/DonationLocation");

// Get all donation locations
const getAllDonationLocations = async (req, res) => {
  try {
    const locations = await DonationLocation.findAll();
    res.status(200).json(locations);
  } catch (error) {
    res.status(500).json({ message: "Gagal memuat lokasi donasi" });
  }
};

// Create new donation location
const createDonationLocation = async (req, res) => {
  const { name, address, city, latitude, longitude, is_active } = req.body;

  // Validasi
  if (!name || !address || !city) {
    return res.status(400).json({ 
      message: "Nama, alamat, dan kota harus diisi" 
    });
  }

  try {
    const newLocation = await DonationLocation.create({
      name,
      address,
      city,
      latitude: latitude || null,
      longitude: longitude || null,
      is_active: is_active !== undefined ? is_active : true,
    });
    res.status(201).json(newLocation);
  } catch (error) {
    res.status(400).json({ 
      message: "Gagal menyimpan lokasi donasi",
      error: error.message 
    });
  }
};

// Update donation location
const updateDonationLocation = async (req, res) => {
  const { id } = req.params;
  const { name, address, city, latitude, longitude, is_active } = req.body;

  try {
    const location = await DonationLocation.findByPk(id);
    if (!location) {
      return res.status(404).json({ message: "Lokasi donasi tidak ditemukan" });
    }

    await location.update({
      name: name || location.name,
      address: address || location.address,
      city: city || location.city,
      latitude: latitude !== undefined ? latitude : location.latitude,
      longitude: longitude !== undefined ? longitude : location.longitude,
      is_active: is_active !== undefined ? is_active : location.is_active,
    });

    res.status(200).json(location);
  } catch (error) {
    res.status(500).json({ 
      message: "Gagal update lokasi donasi",
      error: error.message 
    });
  }
};

// Delete donation location
const deleteDonationLocation = async (req, res) => {
  const { id } = req.params;

  try {
    const location = await DonationLocation.findByPk(id);
    if (!location) {
      return res.status(404).json({ message: "Lokasi donasi tidak ditemukan" });
    }

    await location.destroy();
    res.status(200).json({ message: "Lokasi donasi berhasil dihapus" });
  } catch (error) {
    res.status(500).json({ 
      message: "Gagal menghapus lokasi donasi",
      error: error.message 
    });
  }
};

module.exports = {
  getAllDonationLocations,
  createDonationLocation,
  updateDonationLocation,
  deleteDonationLocation,
};
