import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CRUD API Flutter',
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const ProductoScreen(),
    );
  }
}

// Modelo de datos sincronizado con MockAPI
class Producto {
  final String id;
  final String nombre;
  final String precio;
  final String descripcion;

  Producto({
    required this.id,
    required this.nombre,
    required this.precio,
    required this.descripcion,
  });

  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      id: json['id'].toString(),
      nombre: json['nombre'] ?? '',
      precio: json['precio'].toString(),
      descripcion: json['descripcion'] ?? '',
    );
  }
}

class ProductoScreen extends StatefulWidget {
  const ProductoScreen({super.key});

  @override
  State<ProductoScreen> createState() => _ProductoScreenState();
}

class _ProductoScreenState extends State<ProductoScreen> {
  // REEMPLAZA ESTA URL CON TU ENDPOINT DE MOCKAPI
  final String baseUrl = 'https://6b161a104dc1db2e1e171794.mockapi.io/productos';

  List<Producto> _productos = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _obtenerProductos();
  }

  // READ (GET)
  Future<void> _obtenerProductos() async {
    setState(() => _cargando = true);
    try {
      final res = await http.get(Uri.parse(baseUrl));
      if (res.statusCode == 200) {
        final List data = json.decode(utf8.decode(res.bodyBytes));
        setState(() {
          _productos = data.map((e) => Producto.fromJson(e)).toList();
        });
      }
    } catch (e) {
      _mostrarMensaje('Error al conectar con la API');
    } finally {
      setState(() => _cargando = false);
    }
  }

  // CREATE (POST)
  Future<void> _crearProducto(String nombre, String precio, String descripcion) async {
    final res = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'nombre': nombre,
        'precio': precio,
        'descripcion': descripcion,
      }),
    );
    if (res.statusCode == 201) {
      _obtenerProductos();
      _mostrarMensaje('Producto creado');
    }
  }

  // UPDATE (PUT)
  Future<void> _actualizarProducto(String id, String nombre, String precio, String descripcion) async {
    final res = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'nombre': nombre,
        'precio': precio,
        'descripcion': descripcion,
      }),
    );
    if (res.statusCode == 200) {
      _obtenerProductos();
      _mostrarMensaje('Producto actualizado');
    }
  }

  // DELETE (DELETE)
  Future<void> _eliminarProducto(String id) async {
    final res = await http.delete(Uri.parse('$baseUrl/$id'));
    if (res.statusCode == 200) {
      _obtenerProductos();
      _mostrarMensaje('Producto eliminado');
    }
  }

  void _mostrarMensaje(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  void _abrirFormulario({Producto? producto}) {
    final nombreCtrl = TextEditingController(text: producto?.nombre ?? '');
    final precioCtrl = TextEditingController(text: producto?.precio ?? '');
    final descCtrl = TextEditingController(text: producto?.descripcion ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(producto == null ? 'Nuevo Producto' : 'Editar Producto'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nombreCtrl,
                decoration: const InputDecoration(labelText: 'Nombre', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: precioCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Precio', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Descripción', border: OutlineInputBorder()),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () {
              if (nombreCtrl.text.isEmpty || precioCtrl.text.isEmpty) return;
              Navigator.pop(context);
              if (producto == null) {
                _crearProducto(nombreCtrl.text, precioCtrl.text, descCtrl.text);
              } else {
                _actualizarProducto(producto.id, nombreCtrl.text, precioCtrl.text, descCtrl.text);
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario API CRUD'),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _obtenerProductos),
        ],
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _productos.isEmpty
              ? const Center(child: Text('No hay registros. Agrega uno con +'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _productos.length,
                  itemBuilder: (_, i) {
                    final item = _productos[i];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(child: Text(item.id)),
                        title: Text(item.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('S/ ${item.precio} • ${item.descripcion}'),
                        isThreeLine: item.descripcion.isNotEmpty,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _abrirFormulario(producto: item),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _eliminarProducto(item.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
      ),
    );
  }
}