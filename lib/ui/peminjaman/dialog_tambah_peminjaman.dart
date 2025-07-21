import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../bloc/peminjaman/peminjaman_bloc.dart';
import '../../bloc/peminjaman/peminjaman_event.dart';
import '../../model/peminjaman_model.dart';

class DialogTambahPeminjaman extends StatefulWidget {
  final bool isEdit;
  final PeminjamanModel? dataLama;
  final int? index;

  const DialogTambahPeminjaman({
    super.key,
    this.isEdit = false,
    this.dataLama,
    this.index,
  });

  @override
  State<DialogTambahPeminjaman> createState() => _DialogTambahPeminjamanState();
}

class _DialogTambahPeminjamanState extends State<DialogTambahPeminjaman> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _barangController = TextEditingController();

  DateTime? _tanggalPinjam;
  DateTime? _tanggalKembali;
  String? _fileSurat;

  @override
  void initState() {
    super.initState();
    if (widget.isEdit && widget.dataLama != null) {
      _namaController.text = widget.dataLama!.nama;
      _barangController.text = widget.dataLama!.barang;
      _tanggalPinjam = widget.dataLama!.tanggalPinjam;
      _tanggalKembali = widget.dataLama!.tanggalKembali;
      _fileSurat = widget.dataLama!.fileSurat;
    }
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null && result.files.single.path != null) {
      final fileName = result.files.single.name;
      setState(() {
        _fileSurat = fileName;
      });
    }
  }

  Future<void> _pickTanggal(BuildContext context, bool isPinjam) async {
    final result = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (result != null) {
      setState(() {
        if (isPinjam) {
          _tanggalPinjam = result;
        } else {
          _tanggalKembali = result;
        }
      });
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate() &&
        _tanggalPinjam != null &&
        _tanggalKembali != null &&
        _fileSurat != null) {
      final peminjaman = PeminjamanModel(
        nama: _namaController.text,
        barang: _barangController.text,
        tanggalPinjam: _tanggalPinjam!,
        tanggalKembali: _tanggalKembali!,
        fileSurat: _fileSurat!,
        dikembalikan: widget.dataLama?.dikembalikan ?? false,
      );

      if (widget.isEdit && widget.index != null) {
        context.read<PeminjamanBloc>().add(
          EditPeminjaman(index: widget.index!, dataBaru: peminjaman),
        );
      } else {
        context.read<PeminjamanBloc>().add(TambahPeminjaman(peminjaman));
      }


      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Lengkapi semua data, termasuk tanggal dan file surat PDF!"),
        ),
      );
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _barangController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.isEdit ? 'Edit Peminjaman' : 'Tambah Peminjaman'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(labelText: 'Nama Peminjam'),
                validator: (val) => val == null || val.isEmpty ? 'Wajib diisi' : null,
              ),
              TextFormField(
                controller: _barangController,
                decoration: const InputDecoration(labelText: 'Nama Barang'),
                validator: (val) => val == null || val.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _tanggalPinjam == null
                          ? 'Tanggal Pinjam: -'
                          : 'Tanggal Pinjam: ${DateFormat.yMMMd().format(_tanggalPinjam!)}',
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: () => _pickTanggal(context, true),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _tanggalKembali == null
                          ? 'Tanggal Kembali: -'
                          : 'Tanggal Kembali: ${DateFormat.yMMMd().format(_tanggalKembali!)}',
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: () => _pickTanggal(context, false),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _fileSurat == null
                          ? 'Belum pilih file surat'
                          : 'File: $_fileSurat',
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.upload_file),
                    onPressed: _pickFile,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: Text(widget.isEdit ? 'Update' : 'Simpan'),
        ),
      ],
    );
  }
}
