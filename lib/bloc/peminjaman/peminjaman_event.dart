import 'package:equatable/equatable.dart';
import '../../model/peminjaman_model.dart';
import '../../model/barang_model.dart';

abstract class PeminjamanEvent extends Equatable {
  const PeminjamanEvent();

  @override
  List<Object?> get props => [];
}

class LoadPeminjaman extends PeminjamanEvent {}

class TambahPeminjaman extends PeminjamanEvent {
  final PeminjamanModel data;

  const TambahPeminjaman(this.data);

  @override
  List<Object?> get props => [data];
}

class HapusPeminjaman extends PeminjamanEvent {
  final int index;

  const HapusPeminjaman(this.index);

  @override
  List<Object?> get props => [index];
}

class TandaiDikembalikan extends PeminjamanEvent {
  final int index;

  const TandaiDikembalikan(this.index);

  @override
  List<Object?> get props => [index];
}

class EditPeminjaman extends PeminjamanEvent {
  final int index;
  final PeminjamanModel dataBaru;

  const EditPeminjaman({required this.index, required this.dataBaru});

  @override
  List<Object?> get props => [index, dataBaru];
}

class FilterPeminjaman extends PeminjamanEvent {
  final String searchQuery;
  final String filterStatus;

  const FilterPeminjaman({
    required this.searchQuery,
    required this.filterStatus,
  });

  @override
  List<Object?> get props => [searchQuery, filterStatus];
}

// Tambahan Event (opsional tergantung implementasi stok barang)

/// Untuk me-load ulang daftar barang dari sumber data (SharedPreferences misalnya)
class LoadBarang extends PeminjamanEvent {}

/// Untuk menyimpan perubahan pada stok barang (opsional)
class SimpanBarang extends PeminjamanEvent {
  final List<BarangModel> barangList;

  const SimpanBarang(this.barangList);

  @override
  List<Object?> get props => [barangList];
}
