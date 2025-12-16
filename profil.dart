import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  User? user;

  @override
  void initState() {
    super.initState();
    user = _auth.currentUser;
    loadUserData();
  }

  // ================= LOAD DATA FIRESTORE =================
  Future<void> loadUserData() async {
    if (user == null) return;

    final doc = await _firestore.collection("profil").doc(user!.uid).get();

    if (doc.exists) {
      nameController.text = doc["nama"] ?? "";
      emailController.text = doc["email"] ?? user!.email!;
    } else {
      nameController.text = user!.displayName ?? "";
      emailController.text = user!.email ?? "";
    }

    setState(() {});
  }

  // ================= UPDATE PROFIL =================
  Future<void> updateProfile() async {
    try {
      if (nameController.text.isNotEmpty) {
        await user!.updateDisplayName(nameController.text);
      }
      if (emailController.text.isNotEmpty &&
          emailController.text != user!.email) {
        await user!.updateEmail(emailController.text);
      }
      if (passwordController.text.isNotEmpty) {
        await user!.updatePassword(passwordController.text);
      }

      await _firestore.collection("profil").doc(user!.uid).set({
        "nama": nameController.text,
        "email": emailController.text,
      }, SetOptions(merge: true));

      await user!.reload();
      user = _auth.currentUser;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Data akun berhasil diperbarui!")),
      );

      setState(() {});
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal update: $e")));
    }
  }

  // ================= HAPUS AKUN =================
  void deleteAccount() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hapus Akun"),
        content: const Text(
          "Yakin ingin menghapus akun? Tidak bisa dibatalkan.",
        ),
        actions: [
          TextButton(
            child: const Text("Batal"),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: const Text("Hapus", style: TextStyle(color: Colors.red)),
            onPressed: () async {
              Navigator.pop(context);
              try {
                await _firestore.collection("profil").doc(user!.uid).delete();
                await user!.delete();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Akun berhasil dihapus.")),
                );
                Navigator.pushReplacementNamed(context, '/login');
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Gagal menghapus akun: $e")),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 188, 213, 177),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 31, 118, 84),
        elevation: 2,
        title: const Text(
          "Pengaturan Akun",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        toolbarHeight: 46,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 14 : 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 720, // standar portal
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ================= PROFILE CARD =================
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(isMobile ? 16 : 25),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: isMobile ? 30 : 40,
                        backgroundColor: Colors.green.shade100,
                        child: Icon(
                          Icons.person,
                          size: isMobile ? 40 : 50,
                          color: const Color.fromARGB(255, 95, 109, 96),
                        ),
                      ),
                      SizedBox(width: isMobile ? 12 : 20),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nameController.text,
                            style: TextStyle(
                              fontSize: isMobile ? 15 : 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            emailController.text,
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: isMobile ? 11 : 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // ================= FORM =================
                _inputField(
                  controller: nameController,
                  label: "Nama Anda",
                  icon: Icons.person,
                  isMobile: isMobile,
                ),
                SizedBox(height: isMobile ? 16 : 20),
                _inputField(
                  controller: emailController,
                  label: "Email",
                  icon: Icons.email,
                  isMobile: isMobile,
                ),
                SizedBox(height: isMobile ? 16 : 20),
                _inputField(
                  controller: passwordController,
                  label: "Password Baru",
                  icon: Icons.lock,
                  obscure: true,
                  isMobile: isMobile,
                ),

                const SizedBox(height: 30),

                // ================= BUTTON SIMPAN =================
                Center(
                  child: SizedBox(
                    width: isMobile ? double.infinity : 250,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          vertical: isMobile ? 12 : 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        backgroundColor: const Color.fromARGB(255, 31, 119, 84),
                      ),
                      onPressed: updateProfile,
                      child: Text(
                        "Simpan",
                        style: TextStyle(
                          fontSize: isMobile ? 14 : 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // ================= BUTTON HAPUS =================
                Center(
                  child: SizedBox(
                    width: isMobile ? double.infinity : 250,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          vertical: isMobile ? 12 : 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        backgroundColor: Colors.redAccent,
                      ),
                      onPressed: deleteAccount,
                      child: Text(
                        "Hapus Akun",
                        style: TextStyle(
                          fontSize: isMobile ? 14 : 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================= INPUT FIELD =================
  Widget _inputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscure = false,
    required bool isMobile,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: TextStyle(fontSize: isMobile ? 13 : 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(fontSize: isMobile ? 12 : 13),
        prefixIcon: Icon(icon, size: isMobile ? 18 : 20),
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(
          vertical: isMobile ? 10 : 12,
          horizontal: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10), // lebih kotak
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: Color.fromARGB(255, 31, 119, 84),
            width: 1.8,
          ),
        ),
      ),
    );
  }
}
