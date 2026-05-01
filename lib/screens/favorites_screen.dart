import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import '../models/tea_model.dart';
import '../data/tea_database.dart';
import 'tea_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<TeaModel> _favorites = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final favIds = prefs.getStringList('favorites') ?? [];

      final favTeas = favIds
          .map((id) => teaCatalog.firstWhere(
            (t) => t.id == id,
        orElse: () => TeaModel(
          id: 'unknown',
          name: 'Удалённый чай',
          nameOriginal: 'Unknown',
          category: TeaCategory.green,
          description: 'Этот чай больше не доступен',
          region: '-',
          recommendedTemp: 80,
          recommendedTime: 30,
          strength: TeaStrength.medium,
          energy: TeaEnergy.moderate,
          color: TeaColor.yellowGreen,
          taste: TeaTaste.fresh,
          aroma: TeaAroma.fresh,
        ),
      ))
          .toList();

      setState(() {
        _favorites = favTeas;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _removeFavorite(String teaId) async {
    final prefs = await SharedPreferences.getInstance();
    final favIds = prefs.getStringList('favorites') ?? [];
    favIds.remove(teaId);
    await prefs.setStringList('favorites', favIds);
    await _loadFavorites();
  }

  Future<void> _clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('favorites');
    await _loadFavorites();
  }

  // Цвет категории для визуализации (как в других экранах)
  Color _getCategoryColor(TeaCategory category) {
    switch (category) {
      case TeaCategory.white:
        return Colors.grey.shade400;
      case TeaCategory.green:
        return Colors.green.shade600;
      case TeaCategory.yellow:
        return Colors.amber.shade600;
      case TeaCategory.oolong:
        return Colors.teal.shade600;
      case TeaCategory.red:
        return Colors.red.shade600;
      case TeaCategory.puErh:
        return Colors.brown.shade600;
      case TeaCategory.dark:
        return Colors.grey.shade800;
      case TeaCategory.flower:
        return Colors.pink.shade500;
      case TeaCategory.blended:
        return Colors.deepPurple.shade500;  // ✅ Цвет, а не иконка!
      case TeaCategory.herb:
        return Colors.lime.shade600;
      default:
        return Colors.blue;  // ✅ Возвращаем Color
    }
  }

  // Иконка категории
  IconData _getCategoryIcon(TeaCategory category) {
    switch (category) {
      case TeaCategory.white:
        return Icons.ac_unit;
      case TeaCategory.green:
        return Icons.eco;
      case TeaCategory.yellow:
        return Icons.wb_sunny;
      case TeaCategory.oolong:
        return Icons.opacity;
      case TeaCategory.red:
        return Icons.local_fire_department;
      case TeaCategory.puErh:
        return Icons.auto_stories;
      case TeaCategory.dark:
        return Icons.nights_stay;
      case TeaCategory.flower:
        return Icons.local_florist;
      case TeaCategory.blended:
        return Icons.shuffle;  // ✅ Исправлено: blend → shuffle
      case TeaCategory.herb:
        return Icons.grass;    // ✅ Добавлено
      default:
        return Icons.coffee;   // ✅ Возвращаем IconData, а не Color!
    }
  }

  // Название категории для отображения
  String _getCategoryName(TeaCategory category) {
    switch (category) {
      case TeaCategory.white:
        return 'Белый';
      case TeaCategory.green:
        return 'Зелёный';
      case TeaCategory.yellow:
        return 'Жёлтый';
      case TeaCategory.oolong:
        return 'Улун';
      case TeaCategory.red:
        return 'Красный';
      case TeaCategory.puErh:
        return 'Пуэр';
      case TeaCategory.dark:
        return 'Тёмный';
      case TeaCategory.flower:
        return 'Цветочный';
      case TeaCategory.blended:
        return 'Купаж';
      case TeaCategory.herb: // <-- Важно
        return 'Травяной';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Избранное',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        actions: [
          if (_favorites.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: isDark ? Colors.grey[850] : Colors.white,
                    title: Text(
                      'Очистить избранное?',
                      style: TextStyle(color: isDark ? Colors.white : Colors.black),
                    ),
                    content: Text(
                      'Это действие нельзя отменить.',
                      style: TextStyle(color: isDark ? Colors.grey : Colors.grey[600]),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Отмена'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Очистить', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
                if (confirm == true) _clearAll();
              },
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.teal))
          : _favorites.isEmpty
          ? _buildEmptyState()
          : _buildList(),
    );
  }

  Widget _buildEmptyState() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.favorite_border, size: 80, color: Colors.grey[700]),
          const SizedBox(height: 16),
          Text(
            'Пока нет избранных чаёв',
            style: TextStyle(
              fontSize: 18,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Добавляйте чаи в избранное, чтобы найти их здесь',
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.grey[500] : Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            ),
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Перейти в каталог',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList() {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: _favorites.length,
      itemBuilder: (context, index) {
        final tea = _favorites[index];

        return Slidable(
          key: ValueKey(tea.id),
          endActionPane: ActionPane(
            motion: const ScrollMotion(),
            children: [
              SlidableAction(
                onPressed: (_) => _removeFavorite(tea.id),
                backgroundColor: Colors.red[800]!,
                foregroundColor: Colors.white,
                icon: Icons.favorite,
                label: 'Убрать',
              ),
            ],
          ),
          child: _buildTeaCard(tea, context),
        );
      },
    );
  }

  Widget _buildTeaCard(TeaModel tea, BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => TeaDetailScreen(tea: tea),
              ),
            ).then((_) => _loadFavorites());
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[900] : Colors.grey[100],
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.withOpacity(0.1)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                // Иконка категории с цветом
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        _getCategoryColor(tea.category),
                        _getCategoryColor(tea.category).withOpacity(0.6),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    _getCategoryIcon(tea.category),
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),

                // Информация о чае
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tea.name,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.location_on_outlined, size: 14, color: Colors.grey),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              tea.region,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[600],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Теги
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          _buildTag(Icons.thermostat, '${tea.recommendedTemp}°C'),
                          _buildTag(Icons.timer_outlined, '${tea.recommendedTime} сек'),
                          _buildTag(Icons.label, _getCategoryName(tea.category)),
                        ],
                      ),
                    ],
                  ),
                ),

                // Кнопка избранного
                IconButton(
                  icon: const Icon(Icons.favorite, color: Colors.red),
                  onPressed: () => _removeFavorite(tea.id),
                  tooltip: 'Убрать из избранного',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTag(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.grey[600]),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }
}