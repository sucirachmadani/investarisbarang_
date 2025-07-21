import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../bloc/peminjaman/peminjaman_bloc.dart';
import '../../bloc/peminjaman/peminjaman_event.dart';
import '../../bloc/peminjaman/peminjaman_state.dart';
import '../../model/peminjaman_model.dart';
import 'dialog_tambah_peminjaman.dart';

class RiwayatPeminjamanPage extends StatefulWidget {
  const RiwayatPeminjamanPage({super.key});

  @override
  State<RiwayatPeminjamanPage> createState() => _RiwayatPeminjamanPageState();
}

class _RiwayatPeminjamanPageState extends State<RiwayatPeminjamanPage> {
  String _searchQuery = '';
  String _filterStatus = 'Semua';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        title: const Text(
          'Sistem Informasi Peminjaman dan Pengembalian Barang Inventaris',
          style: TextStyle(fontSize: 16),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<PeminjamanBloc>().add(LoadPeminjaman());
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Cari nama atau barang...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value.toLowerCase();
                    });
                  },
                ),
                const SizedBox(height: 8),
                DropdownButton<String>(
                  value: _filterStatus,
                  items: ['Semua', 'Belum dikembalikan', 'Sudah dikembalikan']
                      .map((status) => DropdownMenuItem(
                    value: status,
                    child: Text(status),
                  ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _filterStatus = value!;
                    });
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      body: BlocBuilder<PeminjamanBloc, PeminjamanState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          var filteredList = state.list.where((data) {
            final matchesSearch =
                data.nama.toLowerCase().contains(_searchQuery) ||
                    data.barang.toLowerCase().contains(_searchQuery);
            final matchesFilter = _filterStatus == 'Semua'
                ? true
                : _filterStatus == 'Sudah dikembalikan'
                ? data.dikembalikan
                : !data.dikembalikan;
            return matchesSearch && matchesFilter;
          }).toList();

          if (filteredList.isEmpty) {
            return const Center(child: Text('Data tidak ditemukan.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 80),
            itemCount: filteredList.length,
            itemBuilder: (context, index) {
              final data = filteredList[index];
              final originalIndex = state.list.indexOf(data);

              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${data.nama} - ${data.barang}',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text('Tanggal Pinjam: ${DateFormat.yMMMd().format(data.tanggalPinjam)}'),
                    Text('Tanggal Kembali: ${DateFormat.yMMMd().format(data.tanggalKembali)}'),
                    Text('File Surat: ${data.fileSurat}'),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              data.dikembalikan
                                  ? Icons.check_circle
                                  : Icons.schedule,
                              color: data.dikembalikan
                                  ? Colors.green
                                  : Colors.orange,
                              size: 20,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              data.dikembalikan
                                  ? 'Sudah dikembalikan'
                                  : 'Belum dikembalikan',
                              style: TextStyle(
                                color: data.dikembalikan
                                    ? Colors.green
                                    : Colors.orange,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => BlocProvider.value(
                                    value: context.read<PeminjamanBloc>(),
                                    child: DialogTambahPeminjaman(
                                      isEdit: true,
                                      dataLama: data,
                                      index: originalIndex,
                                    ),
                                  ),
                                );
                              },
                            ),
                            if (!data.dikembalikan)
                              IconButton(
                                icon: const Icon(Icons.check_circle,
                                    color: Colors.green),
                                onPressed: () {
                                  context
                                      .read<PeminjamanBloc>()
                                      .add(TandaiDikembalikan(originalIndex));
                                },
                              ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                context
                                    .read<PeminjamanBloc>()
                                    .add(HapusPeminjaman(originalIndex));
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => BlocProvider.value(
              value: context.read<PeminjamanBloc>(),
              child: const DialogTambahPeminjaman(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}