import 'package:flutter/material.dart';
import '../models/tea_model.dart';
import 'tea_list_screen.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Категории'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ListView(
        children: [
          _buildCategoryTile(context, 'Белый', TeaCategory.white, Icons.ac_unit, Colors.blue),
          _buildCategoryTile(context, 'Зелёный', TeaCategory.green, Icons.spa, Colors.green),
          _buildCategoryTile(context, 'Жёлтый', TeaCategory.yellow, Icons.light_mode, Colors.yellow[700]!),
          _buildCategoryTile(context, 'Улун', TeaCategory.oolong, Icons.filter_drama, Colors.teal),
          _buildCategoryTile(context, 'Красный', TeaCategory.red, Icons.local_fire_department, Colors.red),
          _buildCategoryTile(context, 'Тёмный', TeaCategory.dark, Icons.grass, Colors.brown),
          _buildCategoryTile(context, 'Пуэр', TeaCategory.puErh, Icons.auto_stories, Colors.orange),
          _buildCategoryTile(context, 'Цветочный', TeaCategory.flower, Icons.local_florist, Colors.pink),
          _buildCategoryTile(context, 'Травяной', TeaCategory.herbal, Icons.park, Colors.green[700]!),
          _buildCategoryTile(context, 'Купаж', TeaCategory.blended, Icons.auto_awesome, Colors.purple),
        ],
      ),
    );
  }

  Widget _buildCategoryTile(BuildContext context, String title, TeaCategory category, IconData icon, Color color) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color,
        child: Icon(icon, color: Colors.white),
      ),
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TeaListScreen(category: category),
          ),
        );
      },
    );
  }
}