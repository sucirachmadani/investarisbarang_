import '../core/shared_pref.dart';
import '../model/peminjaman_model.dart';

class PeminjamanRepository {
  final Map<String, int> _stokBarang = {
    'Laptop': 10,
    'Proyektor': 5,
    'Kabel HDMI': 15,
  };

  Future<List<PeminjamanModel>> fetchData() async {
    final data = await SharedPrefHelper.getData();
    return data.map((e) => PeminjamanModel.fromJson(e)).toList();
  }

  Future<void> saveData(List<PeminjamanModel> items) async {
    final jsonData = items.map((e) => e.toJson()).toList();
    await SharedPrefHelper.saveData(jsonData);
  }

  /// Kurangi stok barang
  bool kurangiStok(String namaBarang, int jumlah) {
    if (_stokBarang.containsKey(namaBarang)) {
      if (_stokBarang[namaBarang]! >= jumlah) {
        _stokBarang[namaBarang] = _stokBarang[namaBarang]! - jumlah;
        return true;
      }
    }
    return false;
  }

  /// Tambah stok barang
  void tambahStok(String namaBarang, int jumlah) {
    if (_stokBarang.containsKey(namaBarang)) {
      _stokBarang[namaBarang] = _stokBarang[namaBarang]! + jumlah;
    } else {
      _stokBarang[namaBarang] = jumlah;
    }
  }

  /// (Opsional) Lihat stok barang saat ini
  int getStok(String namaBarang) {
    return _stokBarang[namaBarang] ?? 0;
  }
}
