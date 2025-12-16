import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PemasukanPage extends StatefulWidget {
  const PemasukanPage({super.key});

  @override
  State<PemasukanPage> createState() => _PemasukanPageState();
}

class _PemasukanPageState extends State<PemasukanPage> {
  final TextEditingController nominalController = TextEditingController();
  String selectedJenis = "Uang Saku";

  List<Map<String, dynamic>> dataPemasukan = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // ================= LOAD DATA =================
  void _loadData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final snapshot = await FirebaseFirestore.instance
          .collection("pemasukan")
          .where("uid", isEqualTo: user.uid)
          .orderBy("timestamp", descending: true)
          .get();

      setState(() {
        dataPemasukan = snapshot.docs.map((doc) {
          final data = doc.data();
          return {
            "id": doc.id,
            "tanggal": data["tanggal"] ?? "",
            "jenis": data["jenis"] ?? "",
            "nominal": (data["nominal"] as num?)?.toInt() ?? 0,
          };
        }).toList();
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal load pemasukan")));
    }
  }

  // ================= TAMBAH DATA =================
  Future<void> _tambahPemasukan() async {
    if (nominalController.text.isEmpty) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final now = DateTime.now();
    final tanggal = "${now.day}/${now.month}/${now.year}";
    final nilai =
        int.tryParse(
          nominalController.text.replaceAll(RegExp(r'[^0-9]'), ''),
        ) ??
        0;

    await FirebaseFirestore.instance.collection("pemasukan").add({
      "tanggal": tanggal,
      "jenis": selectedJenis,
      "nominal": nilai,
      "timestamp": Timestamp.fromDate(now),
      "uid": user.uid,
    });

    nominalController.clear();
    _loadData();
  }

  void _hapusData(String id) async {
    await FirebaseFirestore.instance.collection("pemasukan").doc(id).delete();
    _loadData();
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 188, 213, 177),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1F7754),
        toolbarHeight: 48,
        title: const Text("Pemasukan", style: TextStyle(fontSize: 14)),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(isMobile ? 14 : 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Pemasukan",
                    style: TextStyle(
                      fontSize: isMobile ? 18 : 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Kelola data pemasukan keuangan",
                    style: TextStyle(
                      fontSize: isMobile ? 12 : 13,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ================= CARD FORM =================
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: isMobile
                          ? Column(
                              children: [
                                _formJenis(isMobile),
                                const SizedBox(height: 12),
                                _formNominal(isMobile),
                                const SizedBox(height: 16),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: _formButton(isMobile),
                                ),
                              ],
                            )
                          : Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(child: _formJenis(isMobile)),
                                const SizedBox(width: 16),
                                Expanded(child: _formNominal(isMobile)),
                                const SizedBox(width: 16),
                                _formButton(isMobile),
                              ],
                            ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  Text(
                    "Daftar Pemasukan",
                    style: TextStyle(
                      fontSize: isMobile ? 16 : 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // ================= CARD TABLE =================
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columnSpacing: isMobile ? 20 : 40,
                          headingRowHeight: 44,
                          dataRowHeight: 44,
                          headingTextStyle: TextStyle(
                            fontSize: isMobile ? 12 : 13,
                            fontWeight: FontWeight.bold,
                          ),
                          dataTextStyle: TextStyle(
                            fontSize: isMobile ? 11 : 12,
                          ),
                          columns: const [
                            DataColumn(label: Text("Tanggal")),
                            DataColumn(label: Text("Jenis")),
                            DataColumn(label: Text("Nominal")),
                            DataColumn(label: Text("Aksi")),
                          ],
                          rows: dataPemasukan.map((item) {
                            return DataRow(
                              cells: [
                                DataCell(Text(item["tanggal"])),
                                DataCell(Text(item["jenis"])),
                                DataCell(Text("Rp ${item["nominal"]}")),
                                DataCell(
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 18,
                                      color: Colors.red,
                                    ),
                                    onPressed: () => _hapusData(item["id"]),
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ================= FORM WIDGET =================
  Widget _formJenis(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Jenis Pemasukan", style: TextStyle(fontSize: isMobile ? 12 : 14)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.black12),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedJenis,
              style: TextStyle(
                fontSize: isMobile ? 12 : 13,
                color: Colors.black,
              ),
              items: const [
                DropdownMenuItem(value: "Uang Saku", child: Text("Uang Saku")),
                DropdownMenuItem(value: "Gaji", child: Text("Gaji")),
                DropdownMenuItem(value: "Beasiswa", child: Text("Beasiswa")),
                DropdownMenuItem(
                  value: "Uang Lembur",
                  child: Text("Uang Lembur"),
                ),
              ],
              onChanged: (value) {
                setState(() => selectedJenis = value!);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _formNominal(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Nominal (Rp)", style: TextStyle(fontSize: isMobile ? 12 : 14)),
        const SizedBox(height: 6),
        TextField(
          controller: nominalController,
          keyboardType: TextInputType.number,
          style: TextStyle(fontSize: isMobile ? 12 : 13),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            hintText: "Masukkan nominal",
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 14,
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ],
    );
  }

  Widget _formButton(bool isMobile) {
    return SizedBox(
      height: 42,
      child: ElevatedButton(
        onPressed: _tambahPemasukan,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1F7754),
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 24 : 32),
        ),
        child: Text(
          "Tambah",
          style: TextStyle(
            color: Colors.white,
            fontSize: isMobile ? 13 : 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
