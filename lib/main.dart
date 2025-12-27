import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

// Importaciones relativas (más seguras)
import 'firebase_options.dart';
import 'screens/leer_notas_screen.dart';
import 'screens/login_screen.dart';
import 'screens/registro_notas_screen.dart';
import 'screens/registro_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Solo inicializa si no hay ninguna app de Firebase activa
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (e) {
    // Si ya existe o hay un error, lo ignoramos para que la app siga
    print("Firebase ya estaba listo");
  }

  runApp(const AppAutonoma());
}


class AppAutonoma extends StatelessWidget {
  const AppAutonoma({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, 
      title: 'Mi Actividad Autónoma',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/registro': (context) => const RegistroScreen(),
        '/leer': (context) => const LeerNotasScreen(),
        '/registro-notas': (context) => const RegistroNotasScreen(),
      },
      home: const LoginScreen(),
    );
  }
}