import '../model/peminjaman_model.dart';

List<PeminjamanModel> dummyData = [
  PeminjamanModel(
    nama: 'Tono',
    barang: 'Proyektor',
    tanggalPinjam: DateTime.now(),
    tanggalKembali: DateTime.now().add(Duration(days: 2)),
    fileSurat: 'surat_tono.pdf',
  ),
];
