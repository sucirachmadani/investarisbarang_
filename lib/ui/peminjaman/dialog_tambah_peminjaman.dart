import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import '../../model/peminjaman_model.dart';
import '../../repo/peminjaman_repository.dart';

class DialogTambahPeminjaman extends StatefulWidget {
  final PeminjamanModel? editData;
  const DialogTambahPeminjaman({super.key, this.editData});

  @override
  State<DialogTambahPeminjaman> createState() => _DialogTambahPeminjamanState();
}

class _DialogTambahPeminjamanState extends State<DialogTambahPeminjaman> {
  final namaController = TextEditingController();
  final fileSuratController = TextEditingController();
  final jumlahController = TextEditingController();

  String? selectedBarang;
  DateTime? tanggalPinjam;
  DateTime? tanggalKembali;

  final repo = PeminjamanRepository();
  final List<String> daftarBarang = ['Laptop', 'Proyektor', 'Kabel HDMI'];

  @override
  void initState() {
    super.initState();
    final data = widget.editData;
    if (data != null) {
      namaController.text = data.nama;
      selectedBarang = data.barang;
      fileSuratController.text = data.fileSurat;
      jumlahController.text = data.jumlah.toString();
      tanggalPinjam = data.tanggalPinjam;
      tanggalKembali = data.tanggalKembali;
    }
  }

  @override
  void dispose() {
    namaController.dispose();
    fileSuratController.dispose();
    jumlahController.dispose();
    super.dispose();
  }

  /// Fungsi untuk memilih file (opsional)
  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'png'],
    );

    if (result != null) {
      setState(() {
        fileSuratController.text = result.files.single.path ?? '';
      });
      debugPrint("File dipilih: ${fileSuratController.text}");
    }
  }

  void _simpan() {
    if (namaController.text.isEmpty ||
        selectedBarang == null ||
        jumlahController.text.isEmpty ||
        tanggalPinjam == null ||
        tanggalKembali == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Nama, Barang, Jumlah, dan Tanggal wajib diisi!")),
      );
      return;
    }

    final jumlah = int.tryParse(jumlahController.text);
    if (jumlah == null || jumlah <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jumlah harus berupa angka positif')),
      );
      return;
    }

    final stokTersedia = repo.getStok(selectedBarang!);
    final jumlahLama = widget.editData?.jumlah ?? 0;
    final stokDiperiksa = stokTersedia + jumlahLama;

    if (jumlah > stokDiperiksa) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Stok tidak cukup untuk jumlah tersebut! (tersisa: $stokTersedia)',
          ),
        ),
      );
      return;
    }

    // Buat data peminjaman baru
    final data = PeminjamanModel(
      nama: namaController.text,
      barang: selectedBarang!,
      jumlah: jumlah,
      tanggalPinjam: tanggalPinjam!,
      tanggalKembali: tanggalKembali!,
      fileSurat: fileSuratController.text, // opsional (boleh kosong)
      dikembalikan: widget.editData?.dikembalikan ?? false,
    );

    Navigator.pop(context, data);
  }

  @override
  Widget build(BuildContext context) {
    final currentStok =
    selectedBarang != null ? repo.getStok(selectedBarang!) : null;

    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: Row(
        children: [
          Icon(
            widget.editData != null ? Icons.edit : Icons.add_circle,
            color: Colors.blue,
          ),
          const SizedBox(width: 8),
          Text(
            widget.editData != null ? 'Edit Peminjaman' : 'Tambah Peminjaman',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: namaController,
              decoration: const InputDecoration(
                labelText: 'Nama',
                prefixIcon: Icon(Icons.person, color: Colors.blue),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: selectedBarang,
              decoration: const InputDecoration(
                labelText: 'Pilih Barang',
                prefixIcon: Icon(Icons.devices_other, color: Colors.blue),
                border: OutlineInputBorder(),
              ),
              items: daftarBarang.map((barang) {
                return DropdownMenuItem(value: barang, child: Text(barang));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedBarang = value;
                });
              },
            ),
            if (currentStok != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                  'Stok tersedia: $currentStok',
                  style: const TextStyle(fontSize: 14, color: Colors.green),
                ),
              ),

            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    fileSuratController.text.isEmpty
                        ? "Belum ada file dipilih (opsional)"
                        : fileSuratController.text.split('/').last,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      color: fileSuratController.text.isEmpty
                          ? Colors.grey
                          : Colors.black,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.attach_file, color: Colors.blue),
                  onPressed: _pickFile,
                ),
              ],
            ),

            const SizedBox(height: 12),
            TextField(
              controller: jumlahController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Jumlah',
                prefixIcon: Icon(Icons.numbers, color: Colors.blue),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.date_range, color: Colors.blue),
              title: Text(
                tanggalPinjam != null
                    ? 'Tanggal Pinjam: ${DateFormat.yMMMd().format(tanggalPinjam!)}'
                    : 'Pilih Tanggal Pinjam',
              ),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: tanggalPinjam ?? DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (picked != null) setState(() => tanggalPinjam = picked);
              },
            ),
            ListTile(
              leading: const Icon(Icons.event_available, color: Colors.blue),
              title: Text(
                tanggalKembali != null
                    ? 'Tanggal Kembali: ${DateFormat.yMMMd().format(tanggalKembali!)}'
                    : 'Pilih Tanggal Kembali',
              ),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: tanggalKembali ?? DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (picked != null) setState(() => tanggalKembali = picked);
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Batal',
            style: TextStyle(color: Colors.grey),
          ),
        ),
        ElevatedButton.icon(
          onPressed: _simpan,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
          icon: const Icon(Icons.save),
          label: const Text('Simpan'),
        ),
      ],
    );
  }
}
