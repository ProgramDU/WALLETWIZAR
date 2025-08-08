import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'category_screen.dart';
import 'graph_screen.dart';
import 'history_screen.dart';
import 'notifications_screen.dart';
import 'profile_page.dart';
import 'products_screen.dart';
import 'add_category.dart';
import 'add_expense_form.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const CategoryScreen(),
    const GraphScreen(),
    const HistoryScreen(),
    const NotificationsScreen(),
    const ProfilePage(),
  ];

  final List<String> _titles = [
    'Inicio',
    'Categorías',
    'Gráficas',
    'Historial',
    'Notificaciones',
    'Perfil',
  ];

  User? get user => FirebaseAuth.instance.currentUser;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Future<void> _showCategorySelectorDialog() async {
    final currentUser = user;
    if (currentUser == null) return;

    final categoriesSnapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(currentUser.uid)
        .collection('categories')
        .get();

    if (categoriesSnapshot.docs.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No tienes categorías creadas')),
        );
      }
      return;
    }

    String? selectedCategoryId;
    String? selectedCategoryName;

    await showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Selecciona una categoría'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: categoriesSnapshot.docs.length,
              itemBuilder: (context, index) {
                final doc = categoriesSnapshot.docs[index];
                final data = doc.data();
                final name = data['name'] ?? 'Sin nombre';

                return ListTile(
                  title: Text(name),
                  onTap: () {
                    selectedCategoryId = doc.id;
                    selectedCategoryName = name;
                    Navigator.of(ctx).pop();
                  },
                );
              },
            ),
          ),
        );
      },
    );

    if (selectedCategoryId != null && selectedCategoryName != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProductsScreen(
            categoryId: selectedCategoryId!,
            categoryName: selectedCategoryName!,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = user;
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        centerTitle: true,
        backgroundColor: Colors.teal,
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.teal),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.account_balance_wallet,
                      size: 60, color: Colors.white),
                  const SizedBox(height: 10),
                  Text(
                    currentUser?.email ?? 'Usuario',
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Inicio'),
              onTap: () {
                Navigator.pop(context);
                _onItemTapped(0);
              },
            ),
            ListTile(
              leading: const Icon(Icons.category),
              title: const Text('Categorías'),
              onTap: () {
                Navigator.pop(context);
                _onItemTapped(1);
              },
            ),
            ListTile(
              leading: const Icon(Icons.bar_chart),
              title: const Text('Gráficas'),
              onTap: () {
                Navigator.pop(context);
                _onItemTapped(2);
              },
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Historial'),
              onTap: () {
                Navigator.pop(context);
                _onItemTapped(3);
              },
            ),
            ListTile(
              leading: const Icon(Icons.notifications),
              title: const Text('Notificaciones'),
              onTap: () {
                Navigator.pop(context);
                _onItemTapped(4);
              },
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Perfil'),
              onTap: () {
                Navigator.pop(context);
                _onItemTapped(5);
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.shopping_cart, color: Colors.teal),
              title: const Text('Productos'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 18),
              onTap: () {
                Navigator.pop(context);
                _showCategorySelectorDialog();
              },
            ),
          ],
        ),
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.teal,
        onPressed: () {
          if (_selectedIndex == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddCategoryScreen()),
            );
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
            );
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
