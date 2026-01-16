import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class EditPegawaiPage extends StatefulWidget {
  final Map<String, dynamic> pegawai;
  const EditPegawaiPage({Key? key, required this.pegawai}) : super(key: key);

  @override
  State<EditPegawaiPage> createState() => _EditPegawaiPageState();
}

class _EditPegawaiPageState extends State<EditPegawaiPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController nameController;
  late TextEditingController roleController;
  late TextEditingController phoneController;
  late TextEditingController emailController;
  late TextEditingController departmentController;

  final String baseUrl = "http://10.126.11.220:8081/edit_pegawai.php"; // Ganti IP

  @override
  void initState() {
    super.initState();
    final pegawai = widget.pegawai;
    nameController = TextEditingController(text: pegawai['name']);
    roleController = TextEditingController(text: pegawai['role']);
    phoneController = TextEditingController(text: pegawai['phone']);
    emailController = TextEditingController(text: pegawai['email']);
    departmentController = TextEditingController(text: pegawai['department']);
  }

  Future<void> updatePegawai() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final id = widget.pegawai['id'].toString();
      final url = Uri.parse("$baseUrl?id=$id");

      final response = await http.put(
        url,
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
          SnackBar(content: Text(result['message'] ?? 'Berhasil memperbarui data')),
        );
        Navigator.pop(context, true); // Kembali ke list dan refresh
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Gagal memperbarui data')),
        );
      }
    } catch (e) {
      debugPrint("Error update pegawai: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Terjadi kesalahan koneksi ke server")),
      );
    }
  }

  

  @override
  void dispose() {
    nameController.dispose();
    roleController.dispose();
    phoneController.dispose();
    emailController.dispose();
    departmentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Pegawai")),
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
              const SizedBox(height: 8),
              TextFormField(
                controller: roleController,
                decoration: const InputDecoration(labelText: "NIP"),
                validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: phoneController,
                decoration: const InputDecoration(labelText: "phone"),
                validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: emailController,
                decoration: const InputDecoration(labelText: "Nomor email"),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: departmentController,
                decoration: const InputDecoration(labelText: "Departemen"),
                validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: updatePegawai,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text("Perbarui Data"),
              )
            ],
          ),
        ),
      ),
    );
  }
}
