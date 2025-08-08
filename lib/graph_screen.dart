import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class GraphScreen extends StatefulWidget {
  const GraphScreen({super.key});

  @override
  State<GraphScreen> createState() => _GraphScreenState();
}

class _GraphScreenState extends State<GraphScreen> {
  String selectedMonth = DateFormat('MMMM').format(DateTime.now());
  String? selectedCategory;
  String selectedGraphType = 'Pastel';

  List<String> availableMonths = [];
  List<String> availableCategories = [];

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await fetchAvailableMonthsAndCategories();
      if (availableMonths.isNotEmpty && !availableMonths.contains(selectedMonth)) {
        setState(() {
          selectedMonth = availableMonths.first;
        });
      }
    });
  }

  Future<void> fetchAvailableMonthsAndCategories() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final expensesSnapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('expenses')
        .get();

    final categoriesSnapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('categories')
        .get();

    final months = <String>{};
    final categories = <String>{};

    for (var doc in expensesSnapshot.docs) {
      final data = doc.data();
      final timestamp = data['date'] as Timestamp?;
      if (timestamp != null) {
        final date = timestamp.toDate();
        final monthName = DateFormat('MMMM').format(date);
        months.add(monthName);
      }
    }

    for (var doc in categoriesSnapshot.docs) {
      final name = doc.data()['name'] as String?;
      if (name != null && name.isNotEmpty) {
        categories.add(name);
      }
    }

    setState(() {
      availableMonths = months.toList()
        ..sort((a, b) => DateFormat('MMMM').parse(a).month.compareTo(DateFormat('MMMM').parse(b).month));
      availableCategories = categories.toList()..sort();
    });
  }

  Stream<QuerySnapshot> fetchFilteredExpenses() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Stream.empty();

    return FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('expenses')
        .snapshots();
  }

  Map<String, double> aggregateExpenses(QuerySnapshot snapshot) {
    final categoryTotals = <String, double>{};

    for (var doc in snapshot.docs) {
      final data = doc.data() as Map<String, dynamic>;
      final timestamp = data['date'] as Timestamp?;
      final category = data['category'] as String?;
      final amount = (data['amount'] as num?)?.toDouble() ?? 0.0;

      if (timestamp != null && category != null) {
        final date = timestamp.toDate();
        final month = DateFormat('MMMM').format(date);

        if (month == selectedMonth && (selectedCategory == null || selectedCategory == category)) {
          categoryTotals[category] = (categoryTotals[category] ?? 0.0) + amount;
        }
      }
    }

    return categoryTotals;
  }

  Widget buildChart(Map<String, double> dataMap) {
    if (dataMap.isEmpty) {
      return const Center(child: Text("No hay datos para mostrar."));
    }

    switch (selectedGraphType) {
      case 'Barras':
        return BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            titlesData: FlTitlesData(
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    final index = value.toInt();
                    if (index < dataMap.keys.length) {
                      return SideTitleWidget(
                        axisSide: meta.axisSide,
                        child: Text(dataMap.keys.elementAt(index)),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                  reservedSize: 42,
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: true, reservedSize: 40),
              ),
            ),
            borderData: FlBorderData(show: false),
            barGroups: List.generate(dataMap.length, (index) {
              final key = dataMap.keys.elementAt(index);
              final value = dataMap[key]!;
              return BarChartGroupData(
                x: index,
                barRods: [
                  BarChartRodData(toY: value, width: 16, color: Colors.teal),
                ],
              );
            }),
          ),
        );

      case 'Pastel':
        final total = dataMap.values.fold(0.0, (a, b) => a + b);
        return PieChart(
          PieChartData(
            sections: dataMap.entries.map((entry) {
              final percent = (entry.value / total) * 100;
              return PieChartSectionData(
                title: '${entry.key}\n${percent.toStringAsFixed(1)}%',
                value: entry.value,
                radius: 120, // Tamaño aumentado aquí
                color: Colors.primaries[dataMap.keys.toList().indexOf(entry.key) % Colors.primaries.length],
                titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
              );
            }).toList(),
            sectionsSpace: 3,
            centerSpaceRadius: 20,
          ),
        );

      case 'Líneas':
        return LineChart(
          LineChartData(
            lineBarsData: [
              LineChartBarData(
                spots: List.generate(dataMap.length, (index) {
                  final value = dataMap.values.elementAt(index);
                  return FlSpot(index.toDouble(), value);
                }),
                isCurved: true,
                color: Colors.teal,
                barWidth: 3,
                dotData: FlDotData(show: true),
              ),
            ],
            titlesData: FlTitlesData(
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    final index = value.toInt();
                    if (index < dataMap.keys.length) {
                      return SideTitleWidget(
                        axisSide: meta.axisSide,
                        child: Text(dataMap.keys.elementAt(index)),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                  reservedSize: 42,
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: true, reservedSize: 40),
              ),
            ),
            borderData: FlBorderData(show: true),
          ),
        );

      default:
        return const Text("Tipo de gráfico no compatible.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gráficas de Gastos'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Filtros
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: selectedMonth,
                    hint: const Text("Seleccionar mes"),
                    items: availableMonths.map((month) {
                      return DropdownMenuItem(value: month, child: Text(month));
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => selectedMonth = value);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButton<String?>(
                    isExpanded: true,
                    value: selectedCategory,
                    hint: const Text("Seleccionar categoría"),
                    items: [
                      const DropdownMenuItem(value: null, child: Text("Todas")),
                      ...availableCategories.map((category) =>
                          DropdownMenuItem(value: category, child: Text(category))),
                    ],
                    onChanged: (value) => setState(() => selectedCategory = value),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: selectedGraphType,
                    items: const [
                      DropdownMenuItem(value: 'Barras', child: Text("Barras")),
                      DropdownMenuItem(value: 'Líneas', child: Text("Líneas")),
                      DropdownMenuItem(value: 'Pastel', child: Text("Pastel")),
                    ],
                    onChanged: (value) => setState(() {
                      if (value != null) selectedGraphType = value;
                    }),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: fetchFilteredExpenses(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final dataMap = aggregateExpenses(snapshot.data!);
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: buildChart(dataMap),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
