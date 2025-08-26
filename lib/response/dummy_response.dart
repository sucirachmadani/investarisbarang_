import '../model/peminjaman_model.dart';
import '../model/barang_model.dart';

/// Dummy barang
final List<BarangModel> dummyBarang = [
  BarangModel(id: '1', nama: 'Laptop', stok: 5),
  BarangModel(id: '2', nama: 'Proyektor', stok: 2),
  BarangModel(id: '3', nama: 'Speaker', stok: 10),
];

/// Dummy peminjaman
List<PeminjamanModel> dummyData = [
  PeminjamanModel(
    nama: 'Tono',
    barang: 'Proyektor',
    tanggalPinjam: DateTime.now(),
    tanggalKembali: DateTime.now().add(const Duration(days: 2)),
    fileSurat: 'surat_tono.pdf',
    jumlah: 1,
  ),
];

/// Fungsi untuk mengurangi stok barang
bool kurangiStok(String namaBarang, int jumlah) {
  final barang = dummyBarang.firstWhere((b) => b.nama == namaBarang, orElse: () => BarangModel(id: '', nama: '', stok: 0));
  if (barang.stok >= jumlah) {
    barang.stok -= jumlah;
    return true;
  }
  return false;
}

/// Fungsi untuk menambah stok barang saat dikembalikan
void tambahStok(String namaBarang, int jumlah) {
  final barang = dummyBarang.firstWhere((b) => b.nama == namaBarang, orElse: () => BarangModel(id: '', nama: '', stok: 0));
  barang.stok += jumlah;
}
