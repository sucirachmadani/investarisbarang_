import 'package:equatable/equatable.dart';
import '../../model/peminjaman_model.dart';

class PeminjamanState extends Equatable {
  final bool isLoading;
  final List<PeminjamanModel> list;
  final List<PeminjamanModel> filteredList;

  const PeminjamanState({
    this.isLoading = false,
    this.list = const [],
    this.filteredList = const [],
  });

  PeminjamanState copyWith({
    bool? isLoading,
    List<PeminjamanModel>? list,
    List<PeminjamanModel>? filteredList,
  }) {
    return PeminjamanState(
      isLoading: isLoading ?? this.isLoading,
      list: list ?? this.list,
      filteredList: filteredList ?? this.filteredList,
    );
  }

  @override
  List<Object?> get props => [isLoading, list, filteredList];
}
