import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/dish.dart';

// URL y token de tu API. Usa la dirección 10.0.2.2 para el emulador.
const String _apiUrl = 'http://10.0.2.2:5000';
const String _apiToken = 'changeme123';

class ApiService {
  final Map<String, String> _headers = {
    'Authorization': 'Bearer $_apiToken',
    'Content-Type': 'application/json',
  };

  // GET: Obtener todos los platillos
  Future<List<Dish>> getDishes() async {
    final response = await http.get(
      Uri.parse('$_apiUrl/dishes'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      List<dynamic> data = jsonResponse['data'];
      return data.map((json) => Dish.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load dishes');
    }
  }

  // POST: Crear un platillo
  Future<Dish> createDish(Dish dish) async {
    final response = await http.post(
      Uri.parse('$_apiUrl/dishes'),
      headers: _headers,
      body: json.encode(dish.toJson()),
    );

    if (response.statusCode == 201) {
      return dish; // Opcionalmente puedes obtener el objeto completo si la API lo retorna
    } else {
      throw Exception('Failed to create dish');
    }
  }

  // PUT: Actualizar un platillo
  Future<Dish> updateDish(Dish dish) async {
    final response = await http.put(
      Uri.parse('$_apiUrl/dishes/${dish.id}'),
      headers: _headers,
      body: json.encode(dish.toJson()),
    );

    if (response.statusCode == 200) {
      return dish;
    } else {
      throw Exception('Failed to update dish');
    }
  }

  // DELETE: Eliminar un platillo
  Future<void> deleteDish(int id) async {
    final response = await http.delete(
      Uri.parse('$_apiUrl/dishes/$id'),
      headers: _headers,
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete dish');
    }
  }
}
