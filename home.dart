import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  // ================= AMBIL DATA DASHBOARD =================
  Future<Map<String, dynamic>> getDashboardData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return {"masuk": 0, "keluar": 0};

    final uid = user.uid;
    int totalMasuk = 0;
    int totalKeluar = 0;

    final pemasukanSnap = await FirebaseFirestore.instance
        .collection("pemasukan")
        .where("uid", isEqualTo: uid)
        .get();

    for (var d in pemasukanSnap.docs) {
      totalMasuk += (d["nominal"] as num?)?.toInt() ?? 0;
    }

    final pengeluaranSnap = await FirebaseFirestore.instance
        .collection("pengeluaran")
        .where("uid", isEqualTo: uid)
        .get();

    for (var d in pengeluaranSnap.docs) {
      totalKeluar += (d["jumlah"] as num?)?.toInt() ?? 0;
    }

    return {"masuk": totalMasuk, "keluar": totalKeluar};
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 800;

        return Scaffold(
          backgroundColor: const Color.fromARGB(255, 188, 213, 177),

          appBar: isMobile
              ? AppBar(
                  backgroundColor: const Color(0xFF1F7754),
                  toolbarHeight: 48,
                  title: const Text(
                    "Manajemen Keuangan",
                    style: TextStyle(fontSize: 14),
                  ),
                )
              : null,

          drawer: isMobile
              ? Drawer(child: _drawer(context, isMobile: true))
              : null,

          body: isMobile
              ? _dashboardContent(context, isMobile)
              : Row(
                  children: [
                    _drawer(context),
                    Expanded(child: _dashboardContent(context, isMobile)),
                  ],
                ),
        );
      },
    );
  }

  // ================= DRAWER / SIDEBAR =================
  Widget _drawer(BuildContext context, {bool isMobile = false}) {
    return Container(
      width: isMobile ? 170 : 200,
      color: const Color(0xFF1F7754),
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          const Icon(Icons.dashboard, color: Colors.white, size: 32),
          const SizedBox(height: 10),
          const Text(
            "Manajemen\nKeuangan",
            style: TextStyle(color: Colors.white, fontSize: 12),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),

          _menu(Icons.home, "Home", context, "/home"),
          _menu(Icons.trending_up, "Pemasukan", context, "/pemasukan"),
          _menu(Icons.trending_down, "Pengeluaran", context, "/pengeluaran"),
          _menu(Icons.person, "Akun", context, "/akun"),

          const Spacer(),

          ListTile(
            dense: true,
            leading: const Icon(Icons.logout, color: Colors.white, size: 18),
            title: const Text(
              "Logout",
              style: TextStyle(color: Colors.white, fontSize: 12),
            ),
            onTap: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pushReplacementNamed(context, "/login");
            },
          ),
        ],
      ),
    );
  }

  Widget _menu(IconData icon, String text, BuildContext context, String route) {
    return ListTile(
      dense: true,
      leading: Icon(icon, color: Colors.white, size: 18),
      title: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
      onTap: () => Navigator.pushNamed(context, route),
    );
  }

  // ================= CARD STATISTIK =================
  Widget _statCard({
    required String title,
    required String value,
    required Color color,
    required IconData icon,
    required bool isMobile,
  }) {
    return Container(
      width: isMobile ? 140 : 210,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: isMobile ? 22 : 30),
          const SizedBox(height: 8),
          Text(title, style: TextStyle(fontSize: isMobile ? 11 : 14)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: isMobile ? 14 : 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  String _todayDateString() {
    final now = DateTime.now();
    return "${now.day}/${now.month}/${now.year}";
  }

  // ================= DASHBOARD CONTENT =================
  Widget _dashboardContent(BuildContext context, bool isMobile) {
    final user = FirebaseAuth.instance.currentUser;

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 12 : 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Dashboard",
              style: TextStyle(
                fontSize: isMobile ? 18 : 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Login sebagai: ${user?.email ?? "-"}",
              style: TextStyle(fontSize: isMobile ? 12 : 14),
            ),
            Text(
              "Tanggal: ${_todayDateString()}",
              style: TextStyle(fontSize: isMobile ? 11 : 13),
            ),
            const SizedBox(height: 24),

            FutureBuilder<Map<String, dynamic>>(
              future: getDashboardData(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final masuk = snapshot.data!["masuk"];
                final keluar = snapshot.data!["keluar"];
                final saldo = masuk - keluar;

                return Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    _statCard(
                      title: "Pemasukan",
                      value: "Rp $masuk",
                      color: Colors.green,
                      icon: Icons.arrow_upward,
                      isMobile: isMobile,
                    ),
                    _statCard(
                      title: "Pengeluaran",
                      value: "Rp $keluar",
                      color: Colors.red,
                      icon: Icons.arrow_downward,
                      isMobile: isMobile,
                    ),
                    _statCard(
                      title: "Saldo",
                      value: "Rp $saldo",
                      color: Colors.brown,
                      icon: Icons.account_balance_wallet,
                      isMobile: isMobile,
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
