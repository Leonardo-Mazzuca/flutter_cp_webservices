import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const ShipsApp());
}

class ShipsApp extends StatelessWidget {
  const ShipsApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ships App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ApiConfig {
  static const String rm = "99430";
  static const String baseUrl =
      "https://generic-items-api-a785ff596d21.herokuapp.com";
  static String ships() => "$baseUrl/api/navios/$rm";
  static String postShip() => "$baseUrl/api/navios";
  static String deleteShip(String id) => "$baseUrl/api/navios/$rm/$id";
}

class Ship {
  final String id;
  final String imagem;
  final String titulo;
  final String descricao;
  final String tonelagem;
  Ship({
    required this.id,
    required this.imagem,
    required this.titulo,
    required this.descricao,
    required this.tonelagem,
  });

  factory Ship.fromJson(Map<String, dynamic> json) {
    return Ship(
      id: json['id'],
      titulo: json['titulo'],
      tonelagem: json['tonelagem'],
      descricao: json['descricao'],
      imagem: json['imagem'],
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Ship> ships = [];

  @override
  void initState() {
    super.initState();
    fetchShips();
  }

  Future<void> fetchShips() async {
    final response = await http.get(Uri.parse(ApiConfig.ships()));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      setState(() {
        ships = data.map((e) => Ship.fromJson(e)).toList();
      });
    }
  }

  void goToForm({Ship? ship}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ShipsFormPage(ship: ship)),
    );
    fetchShips();
  }

  Future<void> deleteShip(String id) async {
    final response = await http.delete(Uri.parse(ApiConfig.deleteShip(id)));
    if (response.statusCode == 200) {
      await fetchShips();
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Erro ao excluir navio")));
    }
  }

  Future<bool> showConfirmDialog(BuildContext context, String id) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text("Confirmação"),
            content: const Text("Deseja realmente excluir este navio?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text("Cancelar"),
              ),
              TextButton(
                onPressed: () => deleteShip(id),
                child: const Text("Excluir"),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Navios")),
      body: ListView.builder(
        itemCount: ships.length,
        itemBuilder: (context, index) {
          final ship = ships[index];
          return ListTile(
            leading: Image.network(
              ship.imagem,
              height: 50,
              errorBuilder: (_, __, ___) => const Icon(Icons.image),
            ),

            title: Text(ship.titulo),
            subtitle: Text(
              "${ship.descricao.isEmpty ? "" : "Descrição: ${ship.descricao} ,"} Tonelagem: ${ship.tonelagem}",
            ),
            trailing: ElevatedButton(
              onPressed: () async {
                showConfirmDialog(context, ship.id);
              },
              child: const Icon(Icons.delete, color: Colors.red),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => goToForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class ShipsFormPage extends StatefulWidget {
  final Ship? ship;
  const ShipsFormPage({super.key, this.ship});

  @override
  State<ShipsFormPage> createState() => _ShipsFormPageState();
}

class _ShipsFormPageState extends State<ShipsFormPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController tituloController = TextEditingController();
  final TextEditingController descController = TextEditingController();
  final TextEditingController tonaleagemController = TextEditingController();
  final TextEditingController imagemController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.ship != null) {
      tituloController.text = widget.ship!.titulo;
      descController.text = widget.ship!.descricao;
      tonaleagemController.text = widget.ship!.tonelagem;
      imagemController.text = widget.ship!.imagem;
    }
  }

  Future<void> saveShip() async {
    if (_formKey.currentState!.validate()) {
      final Map<String, dynamic> data = {
        "titulo": tituloController.text,
        "descricao": descController.text,
        "tonelagem": tonaleagemController.text,
        "imagem": imagemController.text,
        "rm": "99430",
      };
      if (widget.ship == null) {
        await http.post(
          Uri.parse(ApiConfig.postShip()),
          headers: {"Content-Type": "application/json"},
          body: json.encode(data),
        );
      }

      if (mounted) Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Falha ao salvar')));
    }
  }

  @override
  void dispose() {
    tituloController.dispose();
    descController.dispose();
    tonaleagemController.dispose();
    imagemController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Novo Navio")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: tituloController,
                decoration: const InputDecoration(labelText: "Título"),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Preencha o título' : null,
              ),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: descController,
                      decoration: const InputDecoration(labelText: "Descrição"),
                    ),
                  ),
                ],
              ),
              TextFormField(
                controller: tonaleagemController,
                decoration: const InputDecoration(labelText: "Tonelagem"),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Preencha a tonelagem' : null,
              ),
              TextFormField(
                controller: imagemController,
                decoration: const InputDecoration(labelText: "URL da Imagem"),
                onChanged: (_) => setState(() {}),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Informe a imagem' : null,
              ),
              const SizedBox(height: 10),
              if (imagemController.text.isNotEmpty)
                Image.network(
                  imagemController.text,
                  height: 200,
                  errorBuilder: (_, __, ___) =>
                      const Text("Erro ao carregar imagem"),
                ),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: saveShip, child: const Text("Salvar")),
            ],
          ),
        ),
      ),
    );
  }
}
