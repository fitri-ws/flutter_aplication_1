import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// Halaman
import 'login.dart';
import 'home.dart';
import 'register.dart';
import 'pemasukan.dart';
import 'pengeluaran.dart';
import 'profil.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: double.infinity, // 👈 simulasi tampilan HP di web
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          initialRoute: '/login',

          // 🔒 KUNCI SKALA TEKS
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
              child: child!,
            );
          },

          // 🎨 THEME FONT
          theme: ThemeData(
            textTheme: const TextTheme(
              bodyLarge: TextStyle(fontSize: 16),
              bodyMedium: TextStyle(fontSize: 14),
              bodySmall: TextStyle(fontSize: 12),
              titleLarge: TextStyle(fontSize: 20),
              titleMedium: TextStyle(fontSize: 18),
              titleSmall: TextStyle(fontSize: 16),
            ),
          ),

          routes: {
            '/login': (context) => const Login(),
            '/register': (context) => const RegisterPage(),
            '/home': (context) => const HomePage(),
            '/pemasukan': (context) => const PemasukanPage(),
            '/pengeluaran': (context) => const PengeluaranPage(),
            '/akun': (context) => const ProfilPage(),
          },
        ),
      ),
    );
  }
}
