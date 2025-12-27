import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class RegistroScreen extends StatelessWidget {
  const RegistroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: const Color.fromARGB(255, 39, 40, 43),foregroundColor: Colors.white,), 
      body: formulario(context)
    );
  }
}

Widget formulario(BuildContext context) {
  TextEditingController correo = TextEditingController();
  TextEditingController contrasenia = TextEditingController();
  return Center(
    child: Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center, 
        children: [
          Text(
            "Registro de Usuarios",
            style: TextStyle(
              fontSize: 24, 
              fontWeight: FontWeight.bold, 
              color: const Color.fromARGB(255, 53, 53, 54) 
            ),
          ),
          SizedBox(height: 20), 
          TextField(
            controller: correo,
            decoration: InputDecoration(
              label: Text("Ingrese su correo:"),
              labelStyle: TextStyle(color: const Color.fromARGB(255, 55, 55, 56)),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: const Color.fromARGB(255, 52, 52, 53)),
              ),
            ),
          ),
          TextField(
            controller: contrasenia,
            obscureText: true, 
            decoration: InputDecoration(
              label: Text("Ingrese su contraseña:"),
              labelStyle: TextStyle(color: const Color.fromARGB(255, 78, 78, 80)),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: const Color.fromARGB(255, 71, 72, 73)),
              ),
            ),
          ),
          SizedBox(height: 30),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 69, 69, 70), 
              foregroundColor: Colors.white,
            ),
            onPressed: () => registrar(correo.text, contrasenia.text, context),
            label: Text("Registrarse"),
            icon: Icon(Icons.person_2_sharp),
          ),
          TextButton(
            onPressed: () => Navigator.pushNamed(context, '/login'),
            child: Text(
              "¿Ya tiene una cuenta? inicie sesión aquí",
              style: TextStyle(color: const Color.fromARGB(255, 68, 69, 70)), 
            ),
          ),
        ],
      ),
    ),
  );
}

Future<void> registrar(
  String correo,
  String contrasenia,
  BuildContext context,
) async {
  try {
    final credential = await FirebaseAuth.instance
        .createUserWithEmailAndPassword(email: correo, password: contrasenia);
    
    // ignore: use_build_context_synchronously
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("EXITO", style: TextStyle(color: Colors.indigo)),
          content: Text("Registrado Correctamente"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("OK", style: TextStyle(color: Colors.indigo)),
            )
          ],
        );
      },
    );
    Navigator.pushNamed(context, '/login');
  } on FirebaseAuthException catch (e) {
    if (e.code == 'weak-password') {
      print('The password provided is too weak.');
    } else if (e.code == 'email-already-in-use') {
      print('The account already exists for that email.');
    }
  } catch (e) {
    print(e);
  }
}