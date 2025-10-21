import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AsistenteView extends StatefulWidget {
  const AsistenteView({super.key});

  @override
  State<AsistenteView> createState() => _AsistenteViewState();
}

class _AsistenteViewState extends State<AsistenteView> {
  final _ctrl = TextEditingController();
  List<Map<String, String>> mensajes = [];
  bool enviando = false;

  Future<void> enviarMensaje() async {
    final texto = _ctrl.text.trim();
    if (texto.isEmpty) return;
    setState(() {
      mensajes.add({'role': 'user', 'content': texto});
      _ctrl.clear();
      enviando = true;
    });

    try {
      final resp = await http.post(
        Uri.parse("http://localhost:5161/api/v1/ai/chat"),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          "messages": mensajes,
          "mode": "advisor",
        }),
      );
      final data = json.decode(resp.body);
      final reply = data['reply'] ?? "(sin respuesta)";
      setState(() {
        mensajes.add({'role': 'assistant', 'content': reply});
      });
    } catch (e) {
      setState(() {
        mensajes.add({'role': 'assistant', 'content': 'Error: $e'});
      });
    }
    setState(() => enviando = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chef Cazuela')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: mensajes.length,
              itemBuilder: (context, i) {
                final msg = mensajes[i];
                final isUser = msg['role'] == 'user';
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.orangeAccent : Colors.grey[800],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(msg['content'] ?? ''),
                  ),
                );
              },
            ),
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  decoration: const InputDecoration(
                    hintText: 'Escribe tu consulta...',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.send, color: Colors.orangeAccent),
                onPressed: enviando ? null : enviarMensaje,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
