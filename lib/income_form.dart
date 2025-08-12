import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class IncomeForm extends StatefulWidget {
  const IncomeForm({super.key});

  @override
  State<IncomeForm> createState() => _IncomeFormState();
}

class _IncomeFormState extends State<IncomeForm> {
  final TextEditingController _salaryController = TextEditingController();
  final TextEditingController _savingGoalController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  Future<void> _saveIncomeData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final double salary = double.tryParse(_salaryController.text.trim()) ?? 0;
    final double savingGoal = double.tryParse(_savingGoalController.text.trim()) ?? 0;

    if (salary <= 0 || savingGoal < 0 || savingGoal > salary) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, ingresa datos válidos.')),
      );
      return;
    }

    final double remaining = salary - savingGoal;
    final double weeklyBudget = remaining / 4;

    setState(() => _isLoading = true);

    try {
      // Guardar directamente en el documento del usuario
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set({
        'income': salary,
        'savingGoal': savingGoal,
        'remainingBudget': remaining,
        'weeklyBudget': weeklyBudget,
        'timestamp': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true)); // para no borrar otros campos

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Presupuesto guardado con éxito')),
      );

      Navigator.pop(context, true); // Regresar con resultado "true" para actualizar la pantalla previa
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error al guardar. Intenta de nuevo.')),
      );
    }

    setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _salaryController.dispose();
    _savingGoalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configura tu presupuesto'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const Text(
                'Ingresa tu salario mensual y tu meta de ahorro.',
                style: TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _salaryController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Salario mensual',
                  prefixIcon: Icon(Icons.attach_money),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final salary = double.tryParse(value ?? '');
                  if (salary == null || salary <= 0) {
                    return 'Ingresa un salario válido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _savingGoalController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Meta de ahorro mensual',
                  prefixIcon: Icon(Icons.savings),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final saving = double.tryParse(value ?? '');
                  final salary = double.tryParse(_salaryController.text.trim()) ?? 0;
                  if (saving == null || saving < 0) {
                    return 'Ingresa una meta válida';
                  }
                  if (saving > salary) {
                    return 'La meta no puede ser mayor al salario';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton.icon(
                      icon: const Icon(Icons.save),
                      label: const Text('Guardar presupuesto'),
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          _saveIncomeData();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                        backgroundColor: Colors.teal,
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
