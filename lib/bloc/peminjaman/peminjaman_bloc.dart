import 'package:flutter_bloc/flutter_bloc.dart';
import '../../model/peminjaman_model.dart';
import '../../repo/peminjaman_repository.dart';
import 'peminjaman_event.dart';
import 'peminjaman_state.dart';

class PeminjamanBloc extends Bloc<PeminjamanEvent, PeminjamanState> {
  final PeminjamanRepository repository;

  PeminjamanBloc(this.repository) : super(const PeminjamanState()) {
    on<LoadPeminjaman>(_onLoad);
    on<TambahPeminjaman>(_onTambah);
    on<HapusPeminjaman>(_onHapus);
    on<TandaiDikembalikan>(_onKembalikan);
    on<EditPeminjaman>(_onEdit);
    on<FilterPeminjaman>(_onFilter);
  }

  void _onLoad(LoadPeminjaman event, Emitter<PeminjamanState> emit) async {
    emit(state.copyWith(isLoading: true));
    final data = await repository.fetchData();
    emit(state.copyWith(isLoading: false, list: data, filteredList: data));
  }

  void _onTambah(TambahPeminjaman event, Emitter<PeminjamanState> emit) async {
    final success = repository.kurangiStok(event.data.barang, event.data.jumlah);
    if (!success) {
      emit(state.copyWith(error: 'Stok barang tidak mencukupi.'));
      return;
    }

    final newList = List<PeminjamanModel>.from(state.list)..add(event.data);
    await repository.saveData(newList);
    emit(state.copyWith(list: newList, filteredList: newList));
  }

  void _onHapus(HapusPeminjaman event, Emitter<PeminjamanState> emit) async {
    final deletedItem = state.list[event.index];
    repository.tambahStok(deletedItem.barang, deletedItem.jumlah);

    final newList = List<PeminjamanModel>.from(state.list)..removeAt(event.index);
    await repository.saveData(newList);
    emit(state.copyWith(list: newList, filteredList: newList));
  }

  void _onKembalikan(TandaiDikembalikan event, Emitter<PeminjamanState> emit) async {
    final updated = List<PeminjamanModel>.from(state.list);
    final pinjaman = updated[event.index];

    repository.tambahStok(pinjaman.barang, pinjaman.jumlah);
    updated[event.index] = pinjaman.copyWith(dikembalikan: true);

    await repository.saveData(updated);
    emit(state.copyWith(list: updated, filteredList: updated));
  }

  void _onEdit(EditPeminjaman event, Emitter<PeminjamanState> emit) async {
    final old = state.list[event.index];
    final baru = event.dataBaru;

    // Hitung selisih jumlah untuk stok
    final selisih = baru.jumlah - old.jumlah;

    bool sukses = true;
    if (selisih > 0) {
      sukses = repository.kurangiStok(baru.barang, selisih);
    } else if (selisih < 0) {
      repository.tambahStok(baru.barang, -selisih);
    }

    if (!sukses) {
      emit(state.copyWith(error: 'Stok tidak mencukupi untuk edit.'));
      return;
    }

    final updatedList = List<PeminjamanModel>.from(state.list);
    updatedList[event.index] = baru;

    await repository.saveData(updatedList);
    emit(state.copyWith(list: updatedList, filteredList: updatedList));
  }

  void _onFilter(FilterPeminjaman event, Emitter<PeminjamanState> emit) {
    final filtered = state.list.where((data) {
      final matchesSearch = data.nama.toLowerCase().contains(event.searchQuery.toLowerCase()) ||
          data.barang.toLowerCase().contains(event.searchQuery.toLowerCase());

      final matchesFilter = event.filterStatus == 'Semua'
          ? true
          : event.filterStatus == 'Sudah dikembalikan'
          ? data.dikembalikan
          : !data.dikembalikan;

      return matchesSearch && matchesFilter;
    }).toList();

    emit(state.copyWith(filteredList: filtered));
  }
}
