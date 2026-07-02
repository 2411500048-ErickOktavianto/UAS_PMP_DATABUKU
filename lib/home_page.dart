import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final penulisController = TextEditingController();
  final namaBukuController = TextEditingController();

  final box = Hive.box("bukuBox");

  bool isEdit = false;
  int selectedIndex = -1;

  void simpanData() {
    String penulis = penulisController.text.trim();
    String namaBuku = namaBukuController.text.trim();

    if (penulis.isEmpty || namaBuku.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Penulis dan Nama Buku wajib diisi")));
      return;
    }

    Map<String, dynamic> data = {'penulis': penulis, 'nama_buku': namaBuku};

    if (isEdit) {
      box.putAt(selectedIndex, data);

      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Data buku berhasil diupdate")));
    } else {
      box.add(data);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Data buku berhasil disimpan")));
    }

    clearform();
    setState(() {}); // refresh UI setelah disimpan atau update data
  }

  void editData(int index) {
    var data = box.getAt(index);
    penulisController.text = data['penulis'];
    namaBukuController.text = data['nama_buku'];

    isEdit = true;
    selectedIndex = index;

    setState(() {});
  }

  void hapusData(int index) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Konfirmasi'),
          content: const Text('Yakin ingin menghapus data buku?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Batal'),
            ),

            ElevatedButton(
              onPressed: () {
                box.deleteAt(index);
                Navigator.pop(context);
                setState(() {});

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Data buku berhasil dihapus'),
                  ),
                );
              },
              child: const Text('Hapus'),
            ), // ElevatedButton
          ],
        ); // AlertDialog
      },
    );
  }

  void clearform() {
    penulisController.clear();
    namaBukuController.clear();

    isEdit = false;
    selectedIndex = -1;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("CRUD HIVE DATA BUKU !!!"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

                        const SizedBox(height: 10),

            TextField(
              controller: namaBukuController,
              decoration: const InputDecoration(
                labelText: "Nama Buku",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),
            TextField(
              controller: penulisController,
              decoration: const InputDecoration(
                labelText: "Penulis",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: simpanData,
                child: Text(isEdit ? "Update" : "Simpan"),
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: ValueListenableBuilder(
                valueListenable: box.listenable(),
                builder: (context, value, child) {
                  if (box.isEmpty) {
                    return const Center(
                      child: Text("Belum ada data buku"),
                    );
                  }

                  return ListView.builder(
                    itemCount: box.length,
                    itemBuilder: (context, index) {
                      var data = box.getAt(index);
                      return Card(
                        child: ListTile(
                          title: Text(data['nama_buku']),
                          subtitle: Text(data['penulis']),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () {
                                  editData(index);
                                },
                              ),

                              IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () {
                                  hapusData(index);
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