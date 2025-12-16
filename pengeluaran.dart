import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PengeluaranPage extends StatefulWidget {
  const PengeluaranPage({super.key});

  @override
  State<PengeluaranPage> createState() => _PengeluaranPageState();
}

class _PengeluaranPageState extends State<PengeluaranPage> {
  final User user = FirebaseAuth.instance.currentUser!;

  List<Map<String, dynamic>> pengeluaranList = [];
  TextEditingController jumlahController = TextEditingController();
  TextEditingController kategoriBaruController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // ================= LOAD DATA =================
  Future<void> loadData() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection("pengeluaran")
          .where("uid", isEqualTo: user.uid)
          .orderBy("kategori")
          .get();

      final list = snapshot.docs.map((doc) {
        final data = doc.data();

        int jumlahInt = 0;
        final jumlahRaw = data["jumlah"];
        if (jumlahRaw is int) {
          jumlahInt = jumlahRaw;
        } else if (jumlahRaw is double) {
          jumlahInt = jumlahRaw.toInt();
        } else if (jumlahRaw is String) {
          jumlahInt =
              int.tryParse(jumlahRaw.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
        }

        return {
          "id": doc.id,
          "kategori": data["kategori"] ?? "",
          "jumlah": jumlahInt,
          "catatan": data["catatan"] ?? [],
        };
      }).toList();

      setState(() => pengeluaranList = list);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal load pengeluaran: $e")));
    }
  }

  // ================= TAMBAH KATEGORI BARU =================
  void tambahFiturBaru() {
    kategoriBaruController.clear();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Tambah Kategori Baru"),
        content: TextField(
          controller: kategoriBaruController,
          decoration: const InputDecoration(
            labelText: "Nama kategori",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            child: const Text("Batal"),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 31, 119, 84),
              foregroundColor: Colors.white,
            ),
            child: const Text("Simpan"),
            onPressed: () async {
              if (kategoriBaruController.text.isEmpty) return;

              await FirebaseFirestore.instance.collection("pengeluaran").add({
                "kategori": kategoriBaruController.text,
                "jumlah": 0,
                "catatan": [],
                "tanggal": Timestamp.now(),
                "uid": user.uid,
              });

              Navigator.pop(context);
              loadData();
            },
          ),
        ],
      ),
    );
  }

  // ================= TAMBAH PENGELUARAN =================
  void tambahPengeluaran(int index) {
    final isMobile = MediaQuery.of(context).size.width < 600; // 👈 TAMBAHKAN
    jumlahController.clear();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Tambah Pengeluaran ${pengeluaranList[index]['kategori']}"),
        content: TextField(
          controller: jumlahController,
          keyboardType: TextInputType.number,
          style: TextStyle(fontSize: isMobile ? 12 : 13),
          decoration: InputDecoration(
            labelText: "Jumlah (Rp)",
            labelStyle: TextStyle(fontSize: isMobile ? 12 : 13),
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            child: const Text("Batal"),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 31, 119, 84),
              foregroundColor: Colors.white,
            ),
            child: const Text("Simpan"),
            onPressed: () async {
              if (jumlahController.text.isEmpty) return;

              final nilai =
                  int.tryParse(
                    jumlahController.text.replaceAll(RegExp(r'[^0-9]'), ''),
                  ) ??
                  0;

              final docId = pengeluaranList[index]["id"];
              final catatan = List.from(pengeluaranList[index]["catatan"]);

              catatan.add({
                "jumlah": nilai,
                "tanggal": DateTime.now().toString().substring(0, 16),
              });

              await FirebaseFirestore.instance
                  .collection("pengeluaran")
                  .doc(docId)
                  .update({
                    "jumlah": pengeluaranList[index]["jumlah"] + nilai,
                    "catatan": catatan,
                  });

              Navigator.pop(context);
              loadData();
            },
          ),
        ],
      ),
    );
  }

  // ================= HAPUS KATEGORI =================
  void hapusKategori(int index) async {
    await FirebaseFirestore.instance
        .collection("pengeluaran")
        .doc(pengeluaranList[index]["id"])
        .delete();
    loadData();
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 188, 213, 188),
      appBar: AppBar(
        title: const Text("Pengeluaran"),
        backgroundColor: const Color.fromARGB(255, 31, 119, 84),
        toolbarHeight: 46,
        actions: [
          IconButton(
            icon: const Icon(Icons.add, size: 28),
            onPressed: tambahFiturBaru,
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(isMobile ? 12 : 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000), // 👈 penting
            child: ListView.builder(
              itemCount: pengeluaranList.length,
              itemBuilder: (context, index) {
                final item = pengeluaranList[index];

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: isMobile ? 12 : 20,
                          vertical: isMobile ? 8 : 12,
                        ),
                        title: Text(
                          item["kategori"],
                          style: TextStyle(
                            fontSize: isMobile ? 13 : 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          "Total: Rp ${item["jumlah"]}",
                          style: TextStyle(
                            fontSize: isMobile ? 11 : 13,
                            color: Colors.black54,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(Icons.add, size: isMobile ? 18 : 20),
                              onPressed: () => tambahPengeluaran(index),
                              color: Colors.green,
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.delete,
                                size: isMobile ? 18 : 20,
                              ),
                              onPressed: () => hapusKategori(index),
                              color: Colors.red,
                            ),
                          ],
                        ),
                      ),

                      // ================= CATATAN PENGELUARAN =================
                      if (item["catatan"].isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(
                            left: 16,
                            right: 16,
                            bottom: 10,
                          ),
                          child: Column(
                            children: List.generate(item["catatan"].length, (
                              i,
                            ) {
                              final c = item["catatan"][i];
                              return Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    c["tanggal"],
                                    style: TextStyle(
                                      fontSize: isMobile ? 10 : 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  Text(
                                    "Rp ${c["jumlah"]}",
                                    style: TextStyle(
                                      fontSize: isMobile ? 10 : 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              );
                            }),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
