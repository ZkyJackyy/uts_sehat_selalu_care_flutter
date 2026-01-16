import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
// import 'package:intl/intl.dart';

class TambahPegawaiPage extends StatefulWidget {
  const TambahPegawaiPage({Key? key}) : super(key: key);

  @override
  State<TambahPegawaiPage> createState() => _TambahPegawaiPageState();
}

class _TambahPegawaiPageState extends State<TambahPegawaiPage> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final roleController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final departmentController = TextEditingController();

  final String apiUrl = "http://10.126.11.220:8081/tambah_pegawai.php"; // Ganti IP kamu

  Future<void> tambahPegawai() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        body: {
          "name": nameController.text,
          "role": roleController.text,
          "phone": phoneController.text,
          "email": emailController.text,
          "department": departmentController.text,
        },
      );

      final result = jsonDecode(response.body);
      if (result['isSuccess']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Pegawai berhasil ditambahkan')),
        );
        Navigator.pop(context, true); // kembali ke list dan refresh
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Gagal menambah pegawai')),
        );
      }
    } catch (e) {
      debugPrint("Error tambah pegawai: $e");
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tambah Pegawai")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: "Nama Lengkap"),
                validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
              ),
              TextFormField(
                controller: roleController,
                decoration: const InputDecoration(labelText: "role"),
                validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
              ),
              TextFormField(
                controller: phoneController,
                decoration: const InputDecoration(labelText: "phone"),
                validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
              ),
              TextFormField(
                controller: emailController,
                decoration: const InputDecoration(labelText: "Nomor email"),
                keyboardType: TextInputType.phone,
              ),
              TextFormField(
                controller: departmentController,
                decoration: const InputDecoration(labelText: "Departemen"),
                validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: tambahPegawai,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
                child: const Text("Simpan"),
              )
            ],
          ),
        ),
      ),
    );
  }
}
