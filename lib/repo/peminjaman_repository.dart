import '../core/shared_pref.dart';
import '../model/peminjaman_model.dart';

class PeminjamanRepository {
  Future<List<PeminjamanModel>> fetchData() async {
    final data = await SharedPrefHelper.getData();
    return data.map((e) => PeminjamanModel.fromJson(e)).toList();
  }

  Future<void> saveData(List<PeminjamanModel> items) async {
    final jsonData = items.map((e) => e.toJson()).toList();
    await SharedPrefHelper.saveData(jsonData);
  }
}
