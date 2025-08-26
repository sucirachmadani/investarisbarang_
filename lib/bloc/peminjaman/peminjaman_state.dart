import 'package:equatable/equatable.dart';
import '../../model/peminjaman_model.dart';

class PeminjamanState extends Equatable {
  final bool isLoading;
  final List<PeminjamanModel> list;
  final List<PeminjamanModel> filteredList;
  final String? error;
  final String? message;

  const PeminjamanState({
    this.isLoading = false,
    this.list = const [],
    this.filteredList = const [],
    this.error,
    this.message,
  });

  PeminjamanState copyWith({
    bool? isLoading,
    List<PeminjamanModel>? list,
    List<PeminjamanModel>? filteredList,
    String? error,
    String? message,
  }) {
    return PeminjamanState(
      isLoading: isLoading ?? this.isLoading,
      list: list ?? this.list,
      filteredList: filteredList ?? this.filteredList,
      error: error,
      message: message,
    );
  }

  @override
  List<Object?> get props => [isLoading, list, filteredList, error, message];
}
