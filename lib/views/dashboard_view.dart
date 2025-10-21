import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  double ventasHoy = 0;
  double ventasMes = 0;
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    cargarDatos();
  }

  Future<void> cargarDatos() async {
    try {
      final resp = await http.get(Uri.parse('http://localhost:5161/api/v1/dashboard/kpis'));
      final data = json.decode(resp.body);
      setState(() {
        ventasHoy = (data['ventasDiarias'] ?? 0).toDouble();
        ventasMes = (data['ventasMensuales'] ?? 0).toDouble();
        cargando = false;
      });
    } catch (e) {
      print('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _cardKpi('Ventas hoy', ventasHoy),
                      _cardKpi('Ventas mes', ventasMes),
                    ],
                  ),
                  const SizedBox(height: 30),
                  Expanded(
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        titlesData: FlTitlesData(
                          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)),
                          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)),
                        ),
                        barGroups: [
                          BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: ventasHoy, color: Colors.orangeAccent)]),
                          BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: ventasMes, color: Colors.amberAccent)]),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _cardKpi(String title, double value) => Card(
        color: Colors.grey[900],
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text("Q${value.toStringAsFixed(2)}"),
            ],
          ),
        ),
      );
}
