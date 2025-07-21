import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/peminjaman/peminjaman_bloc.dart';
import 'bloc/peminjaman/peminjaman_event.dart';
import 'repo/peminjaman_repository.dart';
import 'ui/peminjaman/riwayat_peminjaman_page.dart';

void main() {
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<PeminjamanBloc>(
          create: (_) => PeminjamanBloc(PeminjamanRepository())..add(LoadPeminjaman()),
        ),
      ],
      child: MaterialApp(
        title: 'Inventaris Barang',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        home: const RiwayatPeminjamanPage(),
      ),
    ),
  );
}
