import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/tea_model.dart';
import '../data/tea_database.dart'; // Импортируем каталог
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

  /// Загрузка избранного из SharedPreferences и фильтрация по teaCatalog
  Future<void> _loadFavorites() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final favIds = prefs.getStringList('favorites') ?? [];

      if (favIds.isEmpty) {
        setState(() {
          _favorites = [];
          _isLoading = false;
        });
        return;
      }

      // Фильтруем основной каталог, чтобы получить полные объекты TeaModel
      final loadedFavorites = teaCatalog.where((tea) => favIds.contains(tea.id)).toList();

      setState(() {
        _favorites = loadedFavorites;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  /// Удаление чая из избранного
  Future<void> _removeFavorite(TeaModel tea) async {
    final prefs = await SharedPreferences.getInstance();
    final favIds = prefs.getStringList('favorites') ?? [];

    if (favIds.contains(tea.id)) {
      favIds.remove(tea.id);
      await prefs.setStringList('favorites', favIds);
      _loadFavorites(); // Перезагружаем список

      // Опционально: показать Snackbar
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${tea.name} удалён из избранного'),
            duration: const Duration(seconds: 1),
            backgroundColor: Colors.red.shade800,
          ),
        );
      }
    }
  }

  /// Очистка всего избранного
  Future<void> _clearAllFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('favorites');
    _loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Избранное',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
            color: textColor,
          ),
        ),
        actions: [
          if (_favorites.isNotEmpty)
            IconButton(
              icon: Icon(Icons.delete_sweep, color: isDark ? Colors.white70 : Colors.black54),
              tooltip: 'Очистить всё',
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: isDark ? Colors.grey[850] : Colors.white,
                    title: Text('Очистить избранное?', style: TextStyle(color: textColor)),
                    content: Text('Это действие нельзя отменить.', style: TextStyle(color: isDark ? Colors.grey : Colors.grey[600])),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Отмена')),
                      TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Очистить', style: TextStyle(color: Colors.red))),
                    ],
                  ),
                );
                if (confirm == true) {
                  _clearAllFavorites();
                }
              },
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.teal))
          : _favorites.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
        padding: const EdgeInsets.only(bottom: 80),
        itemCount: _favorites.length,
        itemBuilder: (context, index) {
          final tea = _favorites[index];
          return _buildTeaCard(tea, context);
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.favorite_border, size: 80, color: isDark ? Colors.grey[700] : Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Пока нет избранных чаёв',
            style: TextStyle(fontSize: 18, color: isDark ? Colors.grey[400] : Colors.grey[600]),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            ),
            onPressed: () => Navigator.pop(context),
            child: const Text('Перейти в каталог', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildTeaCard(TeaModel tea, BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final catColor = _getCategoryColor(tea.category);
    final catIcon = _getCategoryIcon(tea.category);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Dismissible(
        key: Key(tea.id),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => _removeFavorite(tea),
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: Colors.red.shade800,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(Icons.delete, color: Colors.white, size: 30),
        ),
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
              ).then((_) => _loadFavorites()); // Обновить при возврате
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[900] : Colors.grey[100],
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: catColor.withOpacity(0.3)),
                boxShadow: [
                  BoxShadow(
                    color: catColor.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Icon Container
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [catColor, catColor.withOpacity(0.6)],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(catIcon, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 16),

                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tea.name,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tea.nameOriginal,
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.location_on_outlined, size: 14, color: catColor),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                tea.region,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark ? Colors.grey[500] : Colors.grey[700],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Arrow
                  Icon(Icons.arrow_forward_ios, size: 16, color: isDark ? Colors.grey[600] : Colors.grey[400]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- Helpers for Category Styling ---

  Color _getCategoryColor(TeaCategory category) {
    switch (category) {
      case TeaCategory.white: return Colors.blueGrey.shade400;
      case TeaCategory.green: return Colors.green.shade600;
      case TeaCategory.yellow: return Colors.yellow.shade700;
      case TeaCategory.oolong: return Colors.teal.shade600;
      case TeaCategory.red: return Colors.red.shade700;
      case TeaCategory.puErh: return Colors.brown.shade600;
      case TeaCategory.dark: return Colors.grey.shade800;
      case TeaCategory.flower: return Colors.pink.shade500;
      case TeaCategory.blended: return Colors.deepPurple.shade500; // <-- FIX: Was Icons.blend error
      case TeaCategory.herb: return Colors.lime.shade600; // <-- FIX: Added herb
    }
  }

  IconData _getCategoryIcon(TeaCategory category) {
    switch (category) {
      case TeaCategory.white: return Icons.ac_unit;
      case TeaCategory.green: return Icons.eco;
      case TeaCategory.yellow: return Icons.wb_sunny;
      case TeaCategory.oolong: return Icons.opacity;
      case TeaCategory.red: return Icons.local_fire_department;
      case TeaCategory.puErh: return Icons.auto_stories;
      case TeaCategory.dark: return Icons.nights_stay;
      case TeaCategory.flower: return Icons.local_florist;
      case TeaCategory.blended: return Icons.shuffle; // <-- FIX: Icons.blend doesn't exist
      case TeaCategory.herb: return Icons.grass; // <-- FIX: Added herb
    }
  }

  String _getCategoryName(TeaCategory category) {
    switch (category) {
      case TeaCategory.white: return 'Белые';
      case TeaCategory.green: return 'Зелёные';
      case TeaCategory.yellow: return 'Жёлтые';
      case TeaCategory.oolong: return 'Улуны';
      case TeaCategory.red: return 'Красные';
      case TeaCategory.puErh: return 'Пуэры';
      case TeaCategory.dark: return 'Тёмные';
      case TeaCategory.flower: return 'Цветочные';
      case TeaCategory.blended: return 'Купажи';
      case TeaCategory.herb: return 'Травяные'; // <-- FIX: Added herb
    }
  }
}