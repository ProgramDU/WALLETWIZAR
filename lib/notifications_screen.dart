import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final uid = FirebaseAuth.instance.currentUser?.uid;

  double dailyLimit = 0.0;
  double dailySpent = 0.0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDailyLimit();
  }

  Future<void> _loadDailyLimit() async {
    if (uid == null) return;
    final budgetDoc = await FirebaseFirestore.instance.collection('user_budget').doc(uid).get();
    if (budgetDoc.exists) {
      final data = budgetDoc.data();
      if (data != null) {
        final weeklyBudget = (data['weeklyBudget'] ?? 0.0).toDouble();
        setState(() {
          dailyLimit = weeklyBudget / 7;
        });
        await _calculateDailySpent();
      }
    }
    setState(() {
      isLoading = false;
    });
  }

  Future<void> _calculateDailySpent() async {
    if (uid == null) return;

    DateTime now = DateTime.now();
    DateTime startOfDay = DateTime(now.year, now.month, now.day);
    DateTime endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

    final querySnapshot = await FirebaseFirestore.instance
        .collection('expenses')
        .where('uid', isEqualTo: uid)
        .where('timestamp', isGreaterThanOrEqualTo: startOfDay)
        .where('timestamp', isLessThanOrEqualTo: endOfDay)
        .get();

    double total = 0.0;
    for (var doc in querySnapshot.docs) {
      final data = doc.data();
      total += (data['amount'] ?? 0).toDouble();
    }

    setState(() {
      dailySpent = total;
    });
  }

  List<Widget> _buildNotifications() {
    List<Widget> notifications = [];

    if (dailyLimit == 0) {
      notifications.add(_notificationCard(
        title: 'Configura tu presupuesto semanal',
        subtitle: 'No se encontró un presupuesto semanal definido.',
        icon: Icons.info_outline,
        color: Colors.blue,
      ));
    } else if (dailySpent >= dailyLimit) {
      notifications.add(_notificationCard(
        title: 'Límite diario excedido',
        subtitle:
            'Has gastado \$${dailySpent.toStringAsFixed(2)} que supera el límite diario de \$${dailyLimit.toStringAsFixed(2)}',
        icon: Icons.warning,
        color: Colors.red,
      ));
    } else if (dailySpent >= dailyLimit * 0.8) {
      notifications.add(_notificationCard(
        title: 'Atención: límite cercano',
        subtitle:
            'Has gastado \$${dailySpent.toStringAsFixed(2)}. Te acercas al límite diario de \$${dailyLimit.toStringAsFixed(2)}',
        icon: Icons.info,
        color: Colors.orange,
      ));
    } else {
      notifications.add(_notificationCard(
        title: 'Gastos dentro del límite',
        subtitle:
            'Llevas gastado \$${dailySpent.toStringAsFixed(2)} de \$${dailyLimit.toStringAsFixed(2)} permitidos hoy.',
        icon: Icons.check_circle,
        color: Colors.green,
      ));
    }

    return notifications;
  }

  Widget _notificationCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: Icon(icon, color: color, size: 40),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Notificaciones'),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadDailyLimit,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: ListView(
                  children: [
                    const Text(
                      'Estado de gastos diarios',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    ..._buildNotifications(),
                  ],
                ),
              ),
            ),
    );
  }
}
