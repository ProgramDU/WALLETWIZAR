import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  // Stream para obtener las categorías guardadas en Firestore
  Stream<QuerySnapshot<Map<String, dynamic>>> getCategoriesStream() {
    return FirebaseFirestore.instance.collection('categories').snapshots();
  }

  // 🔹 Función para mostrar diálogo de confirmación de cierre de sesión
  void _confirmarCerrarSesion(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Seguro que quieres cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), // Cancelar
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pop(context); // Cierra el diálogo
              Navigator.pushReplacementNamed(context, '/login'); // Ir al login
            },
            child: const Text('Cerrar sesión', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: const Color(0xFF00C49A),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: () => _confirmarCerrarSesion(context), // 🔹 Agregado
          ),
        ],
      ),
      backgroundColor: const Color(0xFFF4FFF9),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: getCategoriesStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final categories = snapshot.data?.docs ?? [];

          if (categories.isEmpty) {
            return const Center(child: Text('No hay categorías registradas.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final catData = categories[index].data();
              final catId = categories[index].id;
              final catName = catData['name'] ?? 'Sin nombre';
              final catIcon = catData['icon'] ?? 'category'; // nombre del icono o url

              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  leading: _getIconFromName(catIcon),
                  title: Text(catName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    // Navegar a la pantalla de productos/gastos de esta categoría
                    Navigator.pushNamed(
                      context,
                      '/category_expenses',
                      arguments: {'categoryId': catId, 'categoryName': catName},
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  // Función auxiliar para obtener un icono por nombre
  Widget _getIconFromName(String iconName) {
    switch (iconName) {
      case 'food':
        return const Icon(Icons.fastfood, color: Colors.teal);
      case 'transport':
        return const Icon(Icons.directions_car, color: Colors.teal);
      case 'entertainment':
        return const Icon(Icons.movie, color: Colors.teal);
      case 'health':
        return const Icon(Icons.local_hospital, color: Colors.teal);
      default:
        return const Icon(Icons.category, color: Colors.teal);
    }
  }
}
