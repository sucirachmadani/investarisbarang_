class BarangModel {
  final String id;
  final String nama;
  int stok;

  BarangModel({
    required this.id,
    required this.nama,
    required this.stok,
  });

  BarangModel copyWith({String? id, String? nama, int? stok}) {
    return BarangModel(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      stok: stok ?? this.stok,
    );
  }
}
