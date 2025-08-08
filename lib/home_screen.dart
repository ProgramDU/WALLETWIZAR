import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'income_form.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  User? user;
  double weeklyBudget = 0.0;
  double remainingBudget = 0.0;
  double income = 0.0;
  double savingGoal = 0.0;
  double monthlyExpenses = 0.0;
  bool isLoading = true;
  bool _showingIncomeForm = false;

  @override
  void initState() {
    super.initState();
    FirebaseAuth.instance.authStateChanges().listen((u) {
      setState(() {
        user = u;
      });
      if (u != null) {
        _fetchBudgetData();
      } else {
        setState(() {
          isLoading = false;
        });
      }
    });
  }

  Future<void> _fetchBudgetData() async {
    if (user == null) return;

    final doc = await FirebaseFirestore.instance.collection('users').doc(user!.uid).get();
    final data = doc.data();

    if (data != null) {
      income = (data['income'] ?? 0).toDouble();
      savingGoal = (data['savingGoal'] ?? 0).toDouble();
      weeklyBudget = ((income - savingGoal) / 4).toDouble();
      remainingBudget = weeklyBudget;
    }

    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .collection('expenses')
        .get();

    double totalExpenses = 0.0;
    for (var doc in snapshot.docs) {
      totalExpenses += (doc['amount'] ?? 0).toDouble();
    }

    setState(() {
      monthlyExpenses = totalExpenses;
      remainingBudget = weeklyBudget - (totalExpenses / 4);
      isLoading = false;
    });

    if (!_showingIncomeForm && (weeklyBudget == 0)) {
      _showingIncomeForm = true;
      await _showIncomeForm();
      _showingIncomeForm = false;
    }
  }

  Future<void> _showIncomeForm() async {
    final updated = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const IncomeForm(),
    );

    if (updated == true) {
      await _fetchBudgetData();
    }
  }

  Stream<QuerySnapshot> _getCategories() {
    if (user == null) return const Stream.empty();

    return FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .collection('categories')
        .snapshots();
  }

  Future<double> _getTotalSpentInCategory(String categoryName) async {
    if (user == null) return 0.0;

    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .collection('expenses')
        .where('category', isEqualTo: categoryName)
        .get();

    double total = 0.0;
    for (var doc in snapshot.docs) {
      total += (doc['amount'] ?? 0).toDouble();
    }
    return total;
  }

  Widget _buildCategoryCard(String docId, Map<String, dynamic> data) {
    final String name = data['name'] ?? 'Sin nombre';
    final String icon = data['icon'] ?? '💰';

    return FutureBuilder<double>(
      future: _getTotalSpentInCategory(name),
      builder: (context, snapshot) {
        final totalSpent = snapshot.data ?? 0.0;

        return Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 2,
          child: ListTile(
            leading: Text(icon, style: const TextStyle(fontSize: 28)),
            title: Text(name),
            subtitle: Text('Gastado: \$${totalSpent.toStringAsFixed(2)}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.orange),
                  onPressed: () => _editCategory(docId, data),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteCategory(docId),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _editCategory(String docId, Map<String, dynamic> data) async {
    final nameController = TextEditingController(text: data['name']);
    final iconController = TextEditingController(text: data['icon']);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar Categoría'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: iconController,
              decoration: const InputDecoration(labelText: 'Emoji'),
            ),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nombre'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = nameController.text.trim();
              final icon = iconController.text.trim();

              if (name.isNotEmpty && user != null) {
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(user!.uid)
                    .collection('categories')
                    .doc(docId)
                    .update({'name': name, 'icon': icon});
              }
              Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteCategory(String docId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Categoría'),
        content: const Text('¿Seguro que deseas eliminar esta categoría?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true && user != null) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .collection('categories')
          .doc(docId)
          .delete();
    }
  }

  Future<void> _showAddCategoryDialog() async {
    final nameController = TextEditingController();
    final iconController = TextEditingController();

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Nueva Categoría'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nombre'),
            ),
            TextField(
              controller: iconController,
              decoration: const InputDecoration(labelText: 'Emoji o Ícono'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = nameController.text.trim();
              final icon = iconController.text.trim();

              if (name.isNotEmpty && user != null) {
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(user!.uid)
                    .collection('categories')
                    .add({'name': name, 'icon': icon});
              }
              Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.account_balance_wallet, color: Colors.teal),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Presupuesto semanal disponible:',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.orange),
                  onPressed: _showIncomeForm,
                )
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '\$${remainingBudget.toStringAsFixed(2)} / \$${weeklyBudget.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              'Meta de ahorro mensual: \$${savingGoal.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              'Gasto total del mes: \$${monthlyExpenses.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Usuario no autenticado')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inicio'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddCategoryDialog,
        tooltip: 'Agregar Categoría',
        child: const Icon(Icons.category),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildBudgetCard(),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Agregar Gasto'),
              onPressed: () {
                Navigator.pushNamed(context, '/add_expense_form');
              },
            ),
            const SizedBox(height: 16),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Categorías',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _getCategories(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data?.docs ?? [];

                  if (docs.isEmpty) {
                    return const Center(child: Text('No hay categorías aún.'));
                  }

                  return ListView.separated(
                    itemCount: docs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      final data = doc.data() as Map<String, dynamic>;
                      return _buildCategoryCard(doc.id, data);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
