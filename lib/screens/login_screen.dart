import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50], // Fondo suave
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.indigo),
      ),
      body: formulario(context),
    );
  }
}

Widget formulario(BuildContext context) {
  TextEditingController correo = TextEditingController();
  TextEditingController contrasenia = TextEditingController();
  
  return Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icono decorativo para que coincida con Registro
          const Icon(Icons.lock_person_rounded, size: 80, color: Colors.indigo),
          const SizedBox(height: 20),
          const Text(
            "Bienvenido al sistema de notas de gasto",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22, 
              fontWeight: FontWeight.bold, 
              color: Colors.indigo
            ),
          ),
          const SizedBox(height: 30),
          TextField(
            controller: correo,
            decoration: InputDecoration(
              label: const Text("Ingrese su correo:"),
              prefixIcon: const Icon(Icons.email_outlined),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Colors.indigo, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: contrasenia,
            obscureText: true, // Ocultar contraseña
            decoration: InputDecoration(
              label: const Text("Ingrese su contraseña:"),
              prefixIcon: const Icon(Icons.lock_outline),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Colors.indigo, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.indigo,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () => loguearse(correo.text, contrasenia.text, context),
              label: const Text("Iniciar Sesión", style: TextStyle(fontSize: 18)),
              icon: const Icon(Icons.login_rounded),
            ),
          ),
          const SizedBox(height: 15),
          TextButton(
            onPressed: () => Navigator.pushNamed(context, '/registro'),
            child: const Text(
              "¿No tiene una cuenta? regístrese aquí",
              style: TextStyle(color: Colors.indigo, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    ),
  );
}

Future<void> loguearse(String correo, String contrasenia, context) async {
  try {
    final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: correo,
      password: contrasenia,
    );
    
    // ignore: use_build_context_synchronously
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Text("ÉXITO", style: TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold)),
          content: const Text("Inicio de sesión Exitoso"),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK"))
          ],
        );
      },
    );
    // ignore: use_build_context_synchronously
    Navigator.pushNamed(context, '/leer');
  } on FirebaseAuthException catch (e) {
    if (e.code == 'user-not-found') {
      print('No user found for that email.');
    } else if (e.code == 'wrong-password') {
      print('Wrong password provided for that user.');
    }
    
    // ignore: use_build_context_synchronously
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Text("Error", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          content: const Text("Error al iniciar sesión. Verifique sus datos."),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Reintentar"))
          ],
        );
      },
    );
  }
}