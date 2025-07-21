import 'package:equatable/equatable.dart';
import '../../model/peminjaman_model.dart';

/// Event dasar
abstract class PeminjamanEvent extends Equatable {
  const PeminjamanEvent();

  @override
  List<Object?> get props => [];
}

/// Event untuk memuat data peminjaman
class LoadPeminjaman extends PeminjamanEvent {}

/// Event untuk menambahkan data peminjaman
class TambahPeminjaman extends PeminjamanEvent {
  final PeminjamanModel data;
  const TambahPeminjaman(this.data);

  @override
  List<Object?> get props => [data];
}

/// Event untuk menghapus data berdasarkan index
class HapusPeminjaman extends PeminjamanEvent {
  final int index;
  const HapusPeminjaman(this.index);

  @override
  List<Object?> get props => [index];
}

/// Event untuk menandai barang sudah dikembalikan
class TandaiDikembalikan extends PeminjamanEvent {
  final int index;
  const TandaiDikembalikan(this.index);

  @override
  List<Object?> get props => [index];
}

/// Event untuk mengedit data peminjaman berdasarkan index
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
