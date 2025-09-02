import 'package:flutter/material.dart';
import '../models/dish.dart';
import '../services/api_service.dart';

class DishForm extends StatefulWidget {
  final Dish? dish;
  const DishForm({super.key, this.dish});

  @override
  State<DishForm> createState() => _DishFormState();
}

class _DishFormState extends State<DishForm> {
  final _formKey = GlobalKey<FormState>();
  final _apiService = ApiService();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  late TextEditingController _imageUrlController;
  late bool _isVegan;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.dish?.name ?? '');
    _descriptionController = TextEditingController(
      text: widget.dish?.description ?? '',
    );
    _priceController = TextEditingController(
      text: widget.dish?.price.toString() ?? '',
    );
    _imageUrlController = TextEditingController(
      text: widget.dish?.imageUrl ?? '',
    );
    _isVegan = widget.dish?.isVegan ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      final dish = Dish(
        id: widget.dish?.id,
        name: _nameController.text,
        description: _descriptionController.text.isEmpty
            ? null
            : _descriptionController.text,
        price: double.parse(_priceController.text),
        isVegan: _isVegan,
        imageUrl: _imageUrlController.text.isEmpty
            ? null
            : _imageUrlController.text,
      );

      try {
        if (widget.dish == null) {
          await _apiService.createDish(dish);
        } else {
          await _apiService.updateDish(dish);
        }
        Navigator.pop(context, true); // Retorna 'true' para recargar la lista
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.dish == null ? 'Crear Platillo' : 'Editar Platillo'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: (value) =>
                    value!.isEmpty ? 'Ingresa un nombre' : null,
              ),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Descripción'),
              ),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: 'Precio'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) {
                  if (value!.isEmpty) return 'Ingresa un precio';
                  if (double.tryParse(value) == null) return 'Precio inválido';
                  return null;
                },
              ),
              TextFormField(
                controller: _imageUrlController,
                decoration: const InputDecoration(
                  labelText: 'URL de la imagen',
                ),
              ),
              SwitchListTile(
                title: const Text('Es vegano'),
                value: _isVegan,
                onChanged: (bool value) {
                  setState(() {
                    _isVegan = value;
                  });
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submitForm,
                child: Text(widget.dish == null ? 'Crear' : 'Guardar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
