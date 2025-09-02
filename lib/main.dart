import 'package:flutter/material.dart';
import 'models/dish.dart';
import 'services/api_service.dart';
import 'widgets/dish_form.dart'; // Asegúrate de crear este archivo más adelante

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sushi App',
      theme: ThemeData(
        primarySwatch: Colors.red,
        appBarTheme: const AppBarTheme(color: Colors.redAccent),
      ),
      home: const DishesScreen(),
    );
  }
}

class DishesScreen extends StatefulWidget {
  const DishesScreen({super.key});

  @override
  State<DishesScreen> createState() => _DishesScreenState();
}

class _DishesScreenState extends State<DishesScreen> {
  final ApiService _apiService = ApiService();
  late Future<List<Dish>> _dishes;

  @override
  void initState() {
    super.initState();
    _loadDishes();
  }

  void _loadDishes() {
    setState(() {
      _dishes = _apiService.getDishes();
    });
  }

  // Muestra un formulario para crear/editar un platillo
  void _showDishForm({Dish? dish}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DishForm(dish: dish)),
    );
    if (result == true) {
      _loadDishes(); // Recarga la lista si se creó/editó algo
    }
  }

  // Maneja la eliminación del platillo
  void _deleteDish(int id) async {
    try {
      await _apiService.deleteDish(id);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Platillo eliminado')));
      _loadDishes();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error al eliminar: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Menú de Sushi'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadDishes),
        ],
      ),
      body: FutureBuilder<List<Dish>>(
        future: _dishes,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final dish = snapshot.data![index];
                return ListTile(
                  leading: dish.imageUrl != null && dish.imageUrl!.isNotEmpty
                      ? CircleAvatar(
                          backgroundImage: NetworkImage(dish.imageUrl!),
                        )
                      : const CircleAvatar(child: Icon(Icons.fastfood)),
                  title: Text(dish.name),
                  subtitle: Text('\$${dish.price.toStringAsFixed(2)}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _showDishForm(dish: dish),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteDish(dish.id!),
                      ),
                    ],
                  ),
                );
              },
            );
          } else {
            return const Center(child: Text('No hay platillos. ¡Crea uno!'));
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showDishForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
