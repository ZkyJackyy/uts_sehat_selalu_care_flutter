import 'dart:convert';
import 'package:flutter/material.dart';
// import 'package.http/http.dart' as http;
import 'package:http/http.dart' as http;

class ListPegawaiPage extends StatefulWidget {
  const ListPegawaiPage({Key? key}) : super(key: key);

  @override
  State<ListPegawaiPage> createState() => _ListPegawaiPageState();
}

class _ListPegawaiPageState extends State<ListPegawaiPage> {
  List<dynamic> _pegawaiList = [];
  bool _isLoading = true;
  String? _errorMessage; // State untuk menampung pesan error

  // Ganti dengan URL API kamu
  final String _baseUrl = "http://10.126.11.220:8081";

  @override
  void initState() {
    super.initState();
    _fetchPegawai();
  }

  // Fungsi ambil data pegawai dari API
  Future<void> _fetchPegawai() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null; // Reset pesan error setiap kali refresh
    });
    try {
      final response = await http.get(Uri.parse("$_baseUrl/get_pegawai.php"));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['isSuccess'] == true && data['data'] != null) {
          setState(() {
            _pegawaiList = data['data'];
          });
        } else {
          // Kasus ketika isSuccess false atau data null
          setState(() {
            _pegawaiList = [];
          });
        }
      } else {
        // Gagal karena status code bukan 200
        throw Exception("Gagal terhubung ke server: ${response.statusCode}");
      }
    } catch (e) {
      setState(() {
        _errorMessage = "Terjadi kesalahan: ${e.toString()}";
      });
      debugPrint("Error: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Fungsi hapus pegawai
  Future<void> _deletePegawai(String id) async {
    // Tampilkan dialog konfirmasi sebelum menghapus
    final bool? shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: const Text('Apakah Anda yakin ingin menghapus data pegawai ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (shouldDelete != true) return; // Jika user batal, hentikan fungsi

    try {
      final response = await http.post(
        Uri.parse("$_baseUrl/hapus_pegawai.php"),
        body: {"id": id},
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (mounted) { // Pastikan widget masih ada di tree
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Proses selesai'),
              backgroundColor: result['isSuccess'] ? Colors.green : Colors.red,
            ),
          );
        }
        if (result['isSuccess']) {
          _fetchPegawai(); // Refresh list jika berhasil
        }
      }
    } catch (e) {
      debugPrint("Error hapus: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menghapus data. Periksa koneksi Anda.')),
        );
      }
    }
  }

  // Widget untuk body, dipisahkan agar lebih rapi
  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage != null) {
      return _buildErrorState(_errorMessage!);
    }
    if (_pegawaiList.isEmpty) {
      return _buildEmptyState();
    }
    return _buildPegawaiList();
  }

  // Widget untuk tampilan list pegawai
  Widget _buildPegawaiList() {
    return RefreshIndicator(
      onRefresh: _fetchPegawai,
      child: ListView.builder(
        padding: const EdgeInsets.all(8.0),
        itemCount: _pegawaiList.length,
        itemBuilder: (context, index) {
          final pegawai = _pegawaiList[index];
          final nama = pegawai['name'] as String? ?? 'Tanpa Nama';
          final inisial = nama.isNotEmpty ? nama[0].toUpperCase() : '?';

          return Card(
            elevation: 4,
            margin: const EdgeInsets.symmetric(vertical: 8.0),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              leading: CircleAvatar(
                backgroundColor: Colors.blueAccent.shade100,
                child: Text(inisial, style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              title: Text(
                nama,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text("Role: ${pegawai['role'] ?? '-'}"),
                  const SizedBox(height: 2),
                  Text(
                    pegawai['phone'] ?? 'phone tidak tersedia',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    pegawai['department'] ?? 'department tidak tersedia',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
              trailing: _buildPopupMenu(pegawai),
            ),
          );
        },
      ),
    );
  }

  // Widget untuk menu edit & hapus
  Widget _buildPopupMenu(Map<String, dynamic> pegawai) {
    return PopupMenuButton<String>(
      onSelected: (value) {
        if (value == 'edit') {
          Navigator.pushNamed(
            context,
            '/editPegawai',
            arguments: pegawai,
          ).then((_) => _fetchPegawai());
        } else if (value == 'delete') {
          _deletePegawai(pegawai['id']);
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: 'edit',
          child: Row(children: [
            Icon(Icons.edit, color: Colors.green),
            SizedBox(width: 8),
            Text("Edit"),
          ]),
        ),
        const PopupMenuItem(
          value: 'delete',
          child: Row(children: [
            Icon(Icons.delete, color: Colors.red),
            SizedBox(width: 8),
            Text("Hapus"),
          ]),
        ),
      ],
    );
  }

  // Widget untuk tampilan data kosong
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          const Text(
            "Belum Ada Data Pegawai",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            "Tekan tombol '+' untuk menambahkan data baru.",
            style: TextStyle(color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
  
  // Widget untuk tampilan error
  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 80, color: Colors.red[300]),
            const SizedBox(height: 16),
            const Text(
              "Oops, Gagal Memuat Data!",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _fetchPegawai,
              icon: const Icon(Icons.refresh),
              label: const Text("Coba Lagi"),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Daftar Pegawai"),
        backgroundColor: Colors.blueAccent,
        elevation: 2,
      ),
      body: _buildBody(), // Panggil fungsi _buildBody
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            Navigator.pushNamed(context, '/tambahPegawai').then((_) => _fetchPegawai()),
        backgroundColor: Colors.blueAccent,
        tooltip: 'Tambah Pegawai',
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}