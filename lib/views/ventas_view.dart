import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class VentasView extends StatefulWidget {
  const VentasView({super.key});

  @override
  State<VentasView> createState() => _VentasViewState();
}

class _VentasViewState extends State<VentasView> {
  bool cargando = true;
  List ventas = [];

  @override
  void initState() {
    super.initState();
    cargarVentas();
  }

  Future<void> cargarVentas() async {
    try {
      final resp = await http.get(Uri.parse('http://localhost:5161/api/v1/ventas'));
      if (resp.statusCode == 200) {
        final data = json.decode(resp.body);
        setState(() {
          ventas = data;
          cargando = false;
        });
      } else {
        throw Exception('Error ${resp.statusCode}');
      }
    } catch (e) {
      setState(() {
        cargando = false;
      });
      debugPrint('Error al cargar ventas: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ventas')),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : ventas.isEmpty
              ? const Center(child: Text('No hay ventas registradas'))
              : ListView.builder(
                  itemCount: ventas.length,
                  itemBuilder: (context, i) {
                    final v = ventas[i];
                    final items = v['items'] ?? [];
                    return Card(
                      color: Colors.grey[900],
                      margin: const EdgeInsets.all(8),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Venta #${v['id'] ?? i + 1}",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                Text(
                                  "Q${v['total']?.toStringAsFixed(2) ?? '0.00'}",
                                  style: const TextStyle(
                                      color: Colors.orangeAccent,
                                      fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Fecha: ${v['soldAt'] ?? 'Desconocida'}",
                              style: const TextStyle(fontSize: 13),
                            ),
                            const SizedBox(height: 8),
                            const Divider(),
                            const Text("Detalles:", style: TextStyle(fontWeight: FontWeight.bold)),
                            ...items.map<Widget>((it) => Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 2),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          "${it['name'] ?? 'Producto'} x${it['quantity'] ?? 1}",
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                      ),
                                      Text(
                                        "Q${it['lineTotal']?.toStringAsFixed(2) ?? '0.00'}",
                                        style: const TextStyle(color: Colors.amberAccent),
                                      ),
                                    ],
                                  ),
                                )),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
