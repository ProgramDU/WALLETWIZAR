import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class CategoryExpensesScreen extends StatefulWidget {
  final String categoryId;
  final String categoryName;

  const CategoryExpensesScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  State<CategoryExpensesScreen> createState() => _CategoryExpensesScreenState();
}

class _CategoryExpensesScreenState extends State<CategoryExpensesScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  bool _isEditing = false;
  String? _editingExpenseId;

  // Stream para obtener gastos de la categoría
  Stream<QuerySnapshot<Map<String, dynamic>>> getExpensesStream() {
    return FirebaseFirestore.instance
        .collection('expenses')
        .where('categoryId', isEqualTo: widget.categoryId)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  void _showExpenseDialog({Map<String, dynamic>? expenseData}) {
    if (expenseData != null) {
      _isEditing = true;
      _editingExpenseId = expenseData['id'];
      _nameController.text = expenseData['name'] ?? '';
      _amountController.text = (expenseData['amount'] ?? '').toString();
    } else {
      _isEditing = false;
      _editingExpenseId = null;
      _nameController.clear();
      _amountController.clear();
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(_isEditing ? 'Editar gasto' : 'Agregar gasto'),
        content: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nombre del gasto'),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Ingrese un nombre' : null,
              ),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(labelText: 'Monto'),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Ingrese un monto';
                  final amount = double.tryParse(value);
                  if (amount == null || amount <= 0) return 'Monto inválido';
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _clearForm();
            },
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: _saveExpense,
            child: Text(_isEditing ? 'Actualizar' : 'Agregar'),
          ),
        ],
      ),
    );
  }

  void _clearForm() {
    _nameController.clear();
    _amountController.clear();
    _isEditing = false;
    _editingExpenseId = null;
  }

  Future<void> _saveExpense() async {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final amount = double.parse(_amountController.text.trim());

    final expensesCollection = FirebaseFirestore.instance.collection('expenses');

    try {
      if (_isEditing && _editingExpenseId != null) {
        // Actualizar gasto existente
        await expensesCollection.doc(_editingExpenseId).update({
          'name': name,
          'amount': amount,
          'timestamp': FieldValue.serverTimestamp(),
        });
      } else {
        // Crear nuevo gasto
        await expensesCollection.add({
          'name': name,
          'amount': amount,
          'categoryId': widget.categoryId,
          'timestamp': FieldValue.serverTimestamp(),
        });
      }
      Navigator.of(context).pop();
      _clearForm();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al guardar gasto: $e')),
      );
    }
  }

  Future<void> _deleteExpense(String expenseId) async {
    try {
      await FirebaseFirestore.instance.collection('expenses').doc(expenseId).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gasto eliminado')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al eliminar gasto: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Gastos: ${widget.categoryName}'),
        backgroundColor: const Color(0xFF00C49A),
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: getExpensesStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final expenses = snapshot.data?.docs ?? [];

          if (expenses.isEmpty) {
            return const Center(child: Text('No hay gastos registrados.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: expenses.length,
            itemBuilder: (context, index) {
              final exp = expenses[index];
              final data = exp.data();

              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                margin: const EdgeInsets.symmetric(vertical: 6),
                elevation: 2,
                child: ListTile(
                  title: Text(data['name'] ?? 'Sin nombre'),
                  subtitle: Text(
                    data['timestamp'] != null
                        ? (data['timestamp'] as Timestamp).toDate().toLocal().toString()
                        : 'Sin fecha',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '-\$${(data['amount'] ?? 0).toStringAsFixed(2)}',
                        style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.teal),
                        onPressed: () => _showExpenseDialog(
                          expenseData: {
                            'id': exp.id,
                            'name': data['name'],
                            'amount': data['amount'],
                          },
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteExpense(exp.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF00C49A),
        onPressed: () => _showExpenseDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
