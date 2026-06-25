import 'package:flutter/material.dart';
import '../models/mahasiswa.dart';
import '../services/api_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Mahasiswa>> futureMahasiswa;

  final TextEditingController nimController =
      TextEditingController();

  final TextEditingController namaController =
      TextEditingController();

  int? selectedId;
  bool isEdit = false;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() {
    futureMahasiswa = ApiService.getMahasiswa();
  }

  Future<void> simpanData() async {
    bool berhasil = false;

    if (nimController.text.isEmpty ||
        namaController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'NIM dan Nama tidak boleh kosong',
          ),
        ),
      );
      return;
    }

    if (isEdit) {
      berhasil = await ApiService.updateMahasiswa(
        id: selectedId!,
        nim: nimController.text,
        nama: namaController.text,
      );
    } else {
      berhasil = await ApiService.tambahMahasiswa(
        nim: nimController.text,
        nama: namaController.text,
      );
    }

    if (berhasil) {
      nimController.clear();
      namaController.clear();

      setState(() {
        isEdit = false;
        selectedId = null;
        loadData();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEdit
                ? 'Data berhasil diupdate'
                : 'Data berhasil ditambahkan',
          ),
        ),
      );
    }
  }

  Future<void> hapusData(int id) async {
    bool berhasil =
        await ApiService.deleteMahasiswa(id);

    if (berhasil) {
      setState(() {
        loadData();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Data berhasil dihapus',
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Gagal menghapus data',
          ),
        ),
      );
    }
  }

  Future<void> konfirmasiHapus(int id) async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Konfirmasi Hapus',
          ),
          content: const Text(
            'Apakah Anda yakin ingin menghapus data ini?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                await hapusData(id);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    nimController.dispose();
    namaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'REST API FLUTTER',
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nimController,
              decoration: const InputDecoration(
                hintText: 'NIM',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: namaController,
              decoration: const InputDecoration(
                hintText: 'Nama',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: simpanData,
                child: Text(
                  isEdit
                      ? 'Update Data'
                      : 'Simpan Data',
                ),
              ),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: FutureBuilder<List<Mahasiswa>>(
                future: futureMahasiswa,
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child:
                          CircularProgressIndicator(),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Error : ${snapshot.error}',
                      ),
                    );
                  }

                  if (!snapshot.hasData ||
                      snapshot.data!.isEmpty) {
                    return const Center(
                      child: Text(
                        'Data tidak ditemukan',
                      ),
                    );
                  }

                  final mahasiswa =
                      snapshot.data!;

                  return ListView.builder(
                    itemCount:
                        mahasiswa.length,
                    itemBuilder:
                        (context, index) {
                      final m =
                          mahasiswa[index];

                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            child: Text(
                              m.id.toString(),
                            ),
                          ),
                          title: Text(m.nama),
                          subtitle: Text(m.nim),
                          trailing: Row(
                            mainAxisSize:
                                MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color:
                                      Colors.blue,
                                ),
                                onPressed: () {
                                  setState(() {
                                    isEdit = true;
                                    selectedId =
                                        m.id;

                                    nimController
                                            .text =
                                        m.nim;

                                    namaController
                                            .text =
                                        m.nama;
                                  });
                                },
                              ),

                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color:
                                      Colors.red,
                                ),
                                onPressed: () {
                                  konfirmasiHapus(
                                    m.id,
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}