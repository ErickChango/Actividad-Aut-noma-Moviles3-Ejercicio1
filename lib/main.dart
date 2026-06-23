import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const ListaTransferencias());
}

class ListaTransferencias extends StatelessWidget {
  const ListaTransferencias({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Cuerpo(),
    );
  }
}

class Cuerpo extends StatelessWidget {
  const Cuerpo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Transferencias"),
      ),
      body: listaExterna(),
    );
  }
}

// LEER JSON EXTERNO
Future<List> leer(String url) async {
  final respuesta = await http.get(Uri.parse(url));
  final List data = json.decode(respuesta.body);
  return data;
}

// LISTA
Widget listaExterna() {
  String url = "https://jritsqmet.github.io/web-api/depositos.json";

  return FutureBuilder(
    future: leer(url),
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Center(child: Text("Error: ${snapshot.error}"));
      }
      if (snapshot.hasData) {
        final data = snapshot.data!;
        return ListView.builder(
          itemCount: data.length,
          itemBuilder: (context, index) {
            final item = data[index];
            return Card(
              child: ListTile(
                leading: Image.network(
                  item['detalles']['imagen_comprobante'],
                  width: 50,
                  errorBuilder: (context, error, stack) =>
                      const Icon(Icons.account_balance),
                ),
                title: Text(item['banco']),
                subtitle: Text(
                    "${item['origen']['nombre']} → ${item['destino']['nombre']}"),
                trailing: ElevatedButton(
                  onPressed: () => verEstado(context, item),
                  child: const Text("Estado"),
                ),
                onTap: () => verMas(context, item),
              ), // ListTile
            ); // Card
          },
        ); // ListView.builder
      } else {
        return const Center(
          child: CircularProgressIndicator(),
        );
      }
    },
  ); // FutureBuilder
}

// MODAL - VER MÁS
void verMas(BuildContext context, Map item) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(item['banco']),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Fecha: ${item['fecha']}"),
          Text("Monto: \$${item['monto']}"),
          const Divider(),
          Text("Origen: ${item['origen']['nombre']}"),
          Text("Tipo: ${item['origen']['tipo_cuenta']}"),
          Text("Cuenta: ${item['origen']['número_cuenta']}"),
          const Divider(),
          Text("Destino: ${item['destino']['nombre']}"),
          Text("Tipo: ${item['destino']['tipo_cuenta']}"),
          Text("Cuenta: ${item['destino']['número_cuenta']}"),
          const Divider(),
          Text("Método: ${item['detalles']['método_pago']}"),
          Text("Estado: ${item['detalles']['estado']}"),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cerrar"),
        ),
      ],
    ),
  );
}

// MODAL - VER ESTADO
void verEstado(BuildContext context, Map item) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text("Estado de la transferencia"),
      content: Text(
          "La transferencia de ${item['banco']} por \$${item['monto']} está: ${item['detalles']['estado']}"),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cerrar"),
        ),
      ],
    ),
  );
}
