import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../bloc/peminjaman/peminjaman_bloc.dart';
import '../../bloc/peminjaman/peminjaman_event.dart';
import '../../bloc/peminjaman/peminjaman_state.dart';
import '../../model/peminjaman_model.dart';
import 'dialog_tambah_peminjaman.dart';

class RiwayatPeminjamanPage extends StatelessWidget {
  const RiwayatPeminjamanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Peminjaman'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: 'Export ke PDF',
            onPressed: () async {
              final state = context.read<PeminjamanBloc>().state;
              if (state.list.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Tidak ada data untuk diekspor')),
                );
                return;
              }
              final pdf = await generatePDF(state.list);
              await Printing.layoutPdf(onLayout: (format) async => pdf.save());
            },
          ),
        ],
      ),
      body: BlocBuilder<PeminjamanBloc, PeminjamanState>(
        builder: (context, state) {
          if (state.list.isEmpty) {
            return const Center(child: Text('Belum ada data peminjaman.'));
          }
          return ListView.builder(
            itemCount: state.list.length,
            itemBuilder: (context, index) {
              final item = state.list[index];
              return ListTile(
                title: Text(item.nama),
                subtitle: Text(
                  'Barang: ${item.barang}\n'
                      'Jumlah: ${item.jumlah}\n'
                      'Pinjam: ${DateFormat.yMMMd().format(item.tanggalPinjam)}\n'
                      'Kembali: ${DateFormat.yMMMd().format(item.tanggalKembali)}\n'
                      'Status: ${item.dikembalikan ? "Dikembalikan" : "Belum dikembalikan"}',
                ),
                isThreeLine: true,
                trailing: Wrap(
                  spacing: 8,
                  children: [
                    if (!item.dikembalikan)
                      IconButton(
                        icon: const Icon(Icons.check),
                        tooltip: 'Tandai Dikembalikan',
                        onPressed: () {
                          context.read<PeminjamanBloc>().add(
                            TandaiDikembalikan(index),
                          );
                        },
                      ),
                    IconButton(
                      icon: const Icon(Icons.edit),
                      tooltip: 'Edit Data',
                      onPressed: () async {
                        final updated = await showDialog<PeminjamanModel>(
                          context: context,
                          builder: (_) => DialogTambahPeminjaman(editData: item),
                        );
                        if (updated != null) {
                          context.read<PeminjamanBloc>().add(
                            EditPeminjaman(index: index, dataBaru: updated),
                          );
                        }
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      tooltip: 'Hapus',
                      onPressed: () {
                        context.read<PeminjamanBloc>().add(
                          HapusPeminjaman(index),
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await showDialog<PeminjamanModel>(
            context: context,
            builder: (_) => const DialogTambahPeminjaman(),
          );
          if (result != null) {
            context.read<PeminjamanBloc>().add(TambahPeminjaman(result));
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<pw.Document> generatePDF(List<PeminjamanModel> data) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Center(
            child: pw.Text('Riwayat Peminjaman Barang',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.SizedBox(height: 20),
          pw.Table.fromTextArray(
            headers: ['Nama', 'Barang', 'Jumlah', 'Pinjam', 'Kembali', 'Status'],
            data: data.map((item) => [
              item.nama,
              item.barang,
              item.jumlah.toString(),
              DateFormat.yMMMd().format(item.tanggalPinjam),
              DateFormat.yMMMd().format(item.tanggalKembali),
              item.dikembalikan ? 'Dikembalikan' : 'Belum'
            ]).toList(),
          ),
        ],
      ),
    );

    return pdf;
  }
}
