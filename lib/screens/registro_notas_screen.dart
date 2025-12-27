import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class RegistroNotasScreen extends StatelessWidget {
  const RegistroNotasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(backgroundColor: const Color.fromARGB(255, 63, 64, 65),foregroundColor: Colors.white,title: const Text("Nueva Nota"), ), 
      body: const Cuerpo()
    );
  }
}

class Cuerpo extends StatelessWidget {
  const Cuerpo({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: obtenerUid(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color.fromARGB(255, 65, 65, 66)));
        }
        if (!snapshot.hasData || snapshot.data == null) {
          return const Center(
            child: Text("Lo sentimos, no has iniciado sesión"),
          );
        }
        return formulario(snapshot.data, context);
      },
    );
  }
}

Widget formulario(String? idUsuario, context) {
  TextEditingController titulo = TextEditingController();
  TextEditingController descripcion = TextEditingController();
  TextEditingController precio = TextEditingController();

  return Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "Registro de Notas de Gastos",
            style: TextStyle(
              fontSize: 22, 
              fontWeight: FontWeight.bold, 
              color: const Color.fromARGB(255, 73, 74, 77)
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: titulo,
            decoration: InputDecoration(
              label: const Text("Ingrese el titulo:"),
              labelStyle: const TextStyle(color: Color.fromARGB(255, 57, 57, 58)),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Color.fromARGB(255, 63, 63, 65), width: 2),
              ),
            ),
          ),
          TextField(
            controller: descripcion,
            decoration: InputDecoration(
              label: const Text("Ingrese la descripcion:"),
              labelStyle: const TextStyle(color: Color.fromARGB(255, 57, 57, 58)),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Color.fromARGB(255, 45, 45, 46), width: 2),
              ),
            ),
          ),
          TextField(
            controller: precio,
            keyboardType: TextInputType.number, 
            decoration: InputDecoration(
              label: const Text("Ingrese el precio:"),
              labelStyle: const TextStyle(color: Color.fromARGB(255, 62, 62, 63)),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Color.fromARGB(255, 61, 62, 63), width: 2),
              ),
            ),
          ),
          const SizedBox(height: 30),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 59, 60, 61),
            ),
            onPressed: () => guardarNota(
              titulo.text,
              descripcion.text,
              double.parse(precio.text),
              idUsuario,
              context,
            ),
            label: const Text("Guardar"),
            icon: const Icon(Icons.person_2_sharp),
          ),
        ],
      ),
    ),
  );
}

Future<String?> obtenerUid() async {
  User? user = FirebaseAuth.instance.currentUser;
  return user?.uid;
}

Future<void> guardarNota(
  String titulo,
  String descripcion,
  double precio,
  String? usuarioId,
  context,
) async {
  DatabaseReference ref = FirebaseDatabase.instance.ref("notas/$usuarioId");

  await ref.push().set({
    "titulo": titulo,
    "descripcion": descripcion,
    "precio": precio,
  });
  Navigator.pushNamed(context, '/leer');
}