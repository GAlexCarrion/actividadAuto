import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class LeerNotasScreen extends StatelessWidget {
  const LeerNotasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50], // Fondo suave para resaltar las notas
      appBar: AppBar(
        title: const Text("Mis Notas"),
        backgroundColor: Colors.indigo, // Color acorde al resto
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: "Cerrar sesión",
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pushReplacementNamed(context, '/login');
            },
            icon: const Icon(Icons.logout, color: Colors.white), // Cambiado a blanco para contrastar
          ),
        ],
      ),
      body: const Contenido(),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo, // Botón flotante azul
        foregroundColor: Colors.white,
        onPressed: () => Navigator.pushNamed(context, '/registro-notas'),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class Contenido extends StatelessWidget {
  const Contenido({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: obtenerUid(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Colors.indigo));
        }

        if (!snapshot.hasData || snapshot.data == null) {
          return const Center(
            child: Text("Lo sentimos, no has iniciado sesión"),
          );
        }

        return StreamBuilder(
          stream: FirebaseDatabase.instance
              .ref('notas/${snapshot.data}')
              .onValue,
          builder: (context, notasSnapshot) {
            if (notasSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: Colors.indigo));
            }

            if (notasSnapshot.hasError || !notasSnapshot.hasData || notasSnapshot.data!.snapshot.value == null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("No tienes notas guardadas aún", style: TextStyle(color: Colors.grey)),
                    TextButton(
                      onPressed: () => Navigator.pushNamed(context, '/registro-notas'),
                      child: const Text("Registrar notas ahora", style: TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              );
            }
            final data = notasSnapshot.data!.snapshot.value;
            return listaNotas(data);
          },
        );
      },
    );
  }
}

// --- MISMAS FUNCIONES DE LOGICA (SIN CAMBIOS) ---

Future<String?> obtenerUid() async {
  User? user = FirebaseAuth.instance.currentUser;
  return user?.uid;
}

Future<List<dynamic>> mapearLista(Object? data) async {
  List<dynamic> notas = [];
  Map mapNotas = data as Map;
  mapNotas.forEach((clave, valor) {
    notas.add({
      "id": clave,
      "titulo": valor['titulo'],
      "descripcion": valor['descripcion'],
      "precio": valor['precio'],
    });
  });
  return notas;
}

Widget listaNotas(Object? data) {
  return FutureBuilder<List<dynamic>>(
    future: mapearLista(data),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(child: CircularProgressIndicator(color: Colors.indigo));
      }

      if (!snapshot.hasData || snapshot.data!.isEmpty) {
        return const Center(child: Text("No se pudieron procesar las notas"));
      }

      List datita = snapshot.data!;

      return ListView.builder(
        padding: const EdgeInsets.all(10),
        itemCount: datita.length,
        itemBuilder: (context, index) {
          final item = datita[index];
          return Card( // Se agregó Card para que se vea más ordenado
            elevation: 2,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ListTile(
              onTap: () {
                final uid = FirebaseAuth.instance.currentUser?.uid;
                if (uid != null) {
                  formularioEditar(context, uid, item);
                }
              },
              title: Text(
                "${item['titulo'] ?? "Sin título"}",
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Descripción: ${item['descripcion']}"),
                    Text("Precio: \$${item['precio']}", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              trailing: IconButton(
                onPressed: () async {
                  final uid = FirebaseAuth.instance.currentUser?.uid;
                  if (uid != null) {
                    await eliminar(uid, item['id']);
                  }
                },
                icon: const Icon(Icons.delete_sweep, color: Colors.redAccent),
              ),
            ),
          );
        },
      );
    },
  );
}

Future<void> eliminar(String userId, String notaId) async {
  DatabaseReference ref = FirebaseDatabase.instance.ref("notas/$userId/$notaId");
  await ref.remove();
}

void formularioEditar(BuildContext context, String userId, Map<dynamic, dynamic> item) {
  TextEditingController titulo = TextEditingController(text: item['titulo']);
  TextEditingController descripcion = TextEditingController(text: item['descripcion']);
  TextEditingController precio = TextEditingController(text: item['precio'].toString());

  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text("Editar Nota", style: TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titulo,
                decoration: const InputDecoration(labelText: "Título", labelStyle: TextStyle(color: Colors.indigo)),
              ),
              TextField(
                controller: descripcion,
                decoration: const InputDecoration(labelText: "Descripción", labelStyle: TextStyle(color: Colors.indigo)),
              ),
              TextField(
                controller: precio,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Precio", labelStyle: TextStyle(color: Colors.indigo)),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar", style: TextStyle(color: Colors.grey)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.indigo),
            onPressed: () async {
              await actualizarNota(
                userId,
                item['id'],
                titulo.text,
                descripcion.text,
                double.parse(precio.text),
              );
              Navigator.pop(context);
            },
            child: const Text("Actualizar"),
          ),
        ],
      );
    },
  );
}
Future<void> actualizarNota(String userId, String notaId, String titulo, String descripcion, double precio) async {
  DatabaseReference ref = FirebaseDatabase.instance.ref("notas/$userId/$notaId");
  await ref.update({
    "titulo": titulo,
    "descripcion": descripcion,
    "precio": precio,
  });
}