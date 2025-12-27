import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class RegistroScreen extends StatelessWidget {
  const RegistroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Se añade un color de fondo suave
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ), 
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
        mainAxisAlignment: MainAxisAlignment.center, // Centra los elementos verticalmente
        children: [
          Text(
            "Registro de Usuarios",
            style: TextStyle(
              fontSize: 24, 
              fontWeight: FontWeight.bold, 
              color: Colors.indigo // Color cambiado
            ),
          ),
          SizedBox(height: 20), // Espaciado para que no esté pegado
          TextField(
            controller: correo,
            decoration: InputDecoration(
              label: Text("Ingrese su correo:"),
              labelStyle: TextStyle(color: Colors.indigo),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.indigo),
              ),
            ),
          ),
          TextField(
            controller: contrasenia,
            obscureText: true, // Para que no se vea la clave
            decoration: InputDecoration(
              label: Text("Ingrese su contraseña:"),
              labelStyle: TextStyle(color: Colors.indigo),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.indigo),
              ),
            ),
          ),
          SizedBox(height: 30),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.indigo, // Color del botón cambiado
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
              style: TextStyle(color: Colors.indigo), // Color del texto cambiado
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