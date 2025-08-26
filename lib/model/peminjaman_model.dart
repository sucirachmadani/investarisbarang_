class PeminjamanModel {
  final String nama;
  final String barang;
  final int jumlah; // ✅ tambahkan ini
  final DateTime tanggalPinjam;
  final DateTime tanggalKembali;
  final String fileSurat;
  final bool dikembalikan;

  PeminjamanModel({
    required this.nama,
    required this.barang,
    required this.jumlah, // ✅ wajib diisi
    required this.tanggalPinjam,
    required this.tanggalKembali,
    required this.fileSurat,
    this.dikembalikan = false,
  });

  factory PeminjamanModel.fromJson(Map<String, dynamic> json) {
    return PeminjamanModel(
      nama: json['nama'],
      barang: json['barang'],
      jumlah: json['jumlah'], // ✅ ambil dari JSON
      tanggalPinjam: DateTime.parse(json['tanggalPinjam']),
      tanggalKembali: DateTime.parse(json['tanggalKembali']),
      fileSurat: json['fileSurat'],
      dikembalikan: json['dikembalikan'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'nama': nama,
    'barang': barang,
    'jumlah': jumlah, // ✅ simpan ke JSON
    'tanggalPinjam': tanggalPinjam.toIso8601String(),
    'tanggalKembali': tanggalKembali.toIso8601String(),
    'fileSurat': fileSurat,
    'dikembalikan': dikembalikan,
  };

  PeminjamanModel copyWith({
    String? nama,
    String? barang,
    int? jumlah, // ✅ tambahkan di copyWith
    DateTime? tanggalPinjam,
    DateTime? tanggalKembali,
    String? fileSurat,
    bool? dikembalikan,
  }) {
    return PeminjamanModel(
      nama: nama ?? this.nama,
      barang: barang ?? this.barang,
      jumlah: jumlah ?? this.jumlah, // ✅
      tanggalPinjam: tanggalPinjam ?? this.tanggalPinjam,
      tanggalKembali: tanggalKembali ?? this.tanggalKembali,
      fileSurat: fileSurat ?? this.fileSurat,
      dikembalikan: dikembalikan ?? this.dikembalikan,
    );
  }
}
